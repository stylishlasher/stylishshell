pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Системные метрики из /proc и sysfs. Опрос — только пока открыт Dashboard.
Item {
    id: root

    property bool active: false
    property bool gameActive: false
    property real cpu: 0
    property real mem: 0
    property real memUsed: 0
    property real memTotal: 0
    property real swap: 0
    property real swapUsed: 0
    property real cpuTemp: 0
    property real gpu: 0
    property bool gpuAvailable: false
    property string load: ""
    property real rx: 0
    property real tx: 0
    property string iface: ""
    property var disks: []

    property var cpuHistory: []
    property var memHistory: []
    property var gpuHistory: []
    property var netHistory: []

    property var prevCpu: [0, 0]
    property var prevNet: [[0, 0], 0]
    property string cpuTempPath: ""
    property string gpuPath: ""

    function read(f) { f.reload(); return f.text(); }
    function num(f) { return parseFloat(root.read(f)) || 0; }

    function push(list, value) {
        const next = list.concat([value]);
        return next.slice(-34);
    }

    function formatBytes(b) {
        if (b >= 1073741824) return (b / 1073741824).toFixed(1) + " GiB";
        if (b >= 1048576) return (b / 1048576).toFixed(0) + " MiB";
        return Math.round(b / 1024) + " KiB";
    }

    function sample() {
        // CPU
        const stat = root.read(statFile).split("\n");
        for (const line of stat) {
            if (!line.startsWith("cpu ")) continue;
            const f = line.trim().split(/\s+/).slice(1).map(Number);
            const idle = f[3] + f[4];
            const total = f.reduce((a, b) => a + b, 0);
            const prev = root.prevCpu || [0, 0];
            if (total > prev[1]) root.cpu = 1 - (idle - prev[0]) / (total - prev[1]);
            root.prevCpu = [idle, total];
            break;
        }
        root.cpuHistory = root.push(root.cpuHistory, root.cpu);

        // memory
        const kv = {};
        for (const line of root.read(meminfo).split("\n")) {
            const m = line.match(/^(\w+):\s+(\d+)/);
            if (m) kv[m[1]] = Number(m[2]) / 1048576;
        }
        root.memTotal = kv.MemTotal || 0;
        root.memUsed = (kv.MemTotal || 0) - (kv.MemAvailable || 0);
        root.mem = root.memTotal > 0 ? root.memUsed / root.memTotal : 0;
        root.swapUsed = (kv.SwapTotal || 0) - (kv.SwapFree || 0);
        root.swap = kv.SwapTotal > 0 ? (kv.SwapTotal - kv.SwapFree) / kv.SwapTotal : 0;
        root.memHistory = root.push(root.memHistory, root.mem);

        // load
        root.load = root.read(loadavg).split(" ").slice(0, 3).join(" ");

        // network rate
        const route = root.read(routeFile).split("\n").find(l => l.split("\t")[1] === "00000000");
        root.iface = route ? route.split("\t")[0] : "";
        const line = root.read(netdev).split("\n").find(l => l.trim().startsWith(root.iface + ":"));
        if (line) {
            const f = line.split(":")[1].trim().split(/\s+/).map(Number);
            const now = Date.now();
            const [px, pt] = root.prevNet || [[0, 0], 0];
            const dt = (now - pt) / 1000;
            if (pt && dt > 0) {
                root.rx = Math.max(0, (f[0] - px[0]) / dt);
                root.tx = Math.max(0, (f[8] - px[1]) / dt);
            }
            root.prevNet = [[f[0], f[8]], now];
            root.netHistory = root.push(root.netHistory, (root.rx + root.tx) / 1048576);
        }

        if (root.cpuTempPath) root.cpuTemp = root.num(cpuTempFile) / 1000;
        if (root.gpuPath) {
            root.gpu = root.num(gpuFile) / 100;
            root.gpuAvailable = true;
            root.gpuHistory = root.push(root.gpuHistory, root.gpu);
        }
    }

    onActiveChanged: {
        if (root.active) {
            root.sample();
            df.running = true;
        }
    }
    onGameActiveChanged: {
        if (root.gameActive) {
            root.sample();
            df.running = true;
        }
    }

    Component.onCompleted: {
        tempDetect.running = true;
        gpuDetect.running = true;
    }

    Timer {
        running: root.active || root.gameActive
        interval: 2000
        repeat: true
        triggeredOnStart: true
        onTriggered: root.sample()
    }

    Timer {
        running: root.active || root.gameActive
        interval: 30000
        repeat: true
        onTriggered: if (!df.running) df.running = true
    }

    Process {
        id: tempDetect
        command: ["sh", "-c", "for h in /sys/class/hwmon/hwmon*; do n=$(cat \"$h/name\" 2>/dev/null); case \"$n\" in coretemp|k10temp|zenpower|cpu_thermal) echo \"$h/temp1_input\"; break;; esac; done"]
        stdout: StdioCollector {
            onStreamFinished: root.cpuTempPath = this.text.trim()
        }
    }

    Process {
        id: gpuDetect
        command: ["sh", "-c", "for c in /sys/class/drm/card*/device/gpu_busy_percent; do [ -e \"$c\" ] && { echo \"$c\"; break; }; done"]
        stdout: StdioCollector {
            onStreamFinished: root.gpuPath = this.text.trim()
        }
    }

    Process {
        id: df
        command: ["df", "-B1", "--output=target,used,size", "/", "/home"]
        stdout: StdioCollector {
            onStreamFinished: {
                const seen = {};
                root.disks = this.text.trim().split("\n").slice(1)
                    .map(l => l.trim().split(/\s+/))
                    .filter(([m, u, s]) => !seen[u + s] && (seen[u + s] = true))
                    .map(([m, u, s]) => ({ mount: m === "/" ? "root" : m.slice(1), used: Number(u) / Number(s), size: Number(s) }));
            }
        }
    }

    FileView { id: statFile; path: "/proc/stat"; blockAllReads: true }
    FileView { id: meminfo; path: "/proc/meminfo"; blockAllReads: true }
    FileView { id: loadavg; path: "/proc/loadavg"; blockAllReads: true }
    FileView { id: netdev; path: "/proc/net/dev"; blockAllReads: true }
    FileView { id: routeFile; path: "/proc/net/route"; blockAllReads: true }
    FileView { id: cpuTempFile; path: root.cpuTempPath; blockAllReads: true; printErrors: false }
    FileView { id: gpuFile; path: root.gpuPath; blockAllReads: true; printErrors: false }
}
