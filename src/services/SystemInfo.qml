pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import "../theme"

// GUI fastfetch: простые строки из /etc/os-release, uname, lscpu, free, df.
Item {
    id: root

    property var data: ({})
    property bool loaded: false

    readonly property var rows: [
        { key: "os", label: "distribution", glyph: "deployed_code" },
        { key: "kernel", label: "kernel", glyph: "memory" },
        { key: "uptime", label: "uptime", glyph: "schedule" },
        { key: "packages", label: "packages", glyph: "package_2" },
        { key: "shell", label: "shell", glyph: "terminal" },
        { key: "wm", label: "compositor", glyph: "window" },
        { key: "cpu", label: "processor", glyph: "developer_board" },
        { key: "gpu", label: "graphics", glyph: "memory" },
        { key: "memory", label: "memory", glyph: "storage" },
        { key: "disk", label: "disk", glyph: "hard_drive" },
        { key: "terminal", label: "terminal", glyph: "keyboard" }
    ]

    readonly property string resolution: {
        const screens = Quickshell.screens;
        if (!screens || screens.length === 0) return "—";
        const s = screens[0];
        return s.width + " × " + s.height;
    }

    readonly property string theme: MaterialTheme.dark ? "Material You · dark" : "Material You · light"

    function value(key) {
        if (key === "resolution") return root.resolution;
        if (key === "theme") return root.theme;
        return root.data[key] || "—";
    }

    function refresh() {
        if (!proc.running) proc.running = true;
    }

    function _parse(text) {
        const out = ({});
        text.split("\n").forEach(line => {
            const i = line.indexOf("=");
            if (i <= 0) return;
            out[line.slice(0, i).trim()] = line.slice(i + 1).trim();
        });
        root.data = out;
        root.loaded = true;
    }

    Component.onCompleted: proc.running = true

    Process {
        id: proc
        command: ["bash", Quickshell.shellPath("services/sysinfo.sh")]
        stdout: StdioCollector {
            onStreamFinished: if (this.text) root._parse(this.text)
        }
    }
}
