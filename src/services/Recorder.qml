pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Запись через gpu-screen-recorder; файл в state-dir, без сети и лишних процессов.
Item {
    id: root

    readonly property string dir: (Quickshell.env("XDG_STATE_HOME") || (Quickshell.env("HOME") + "/.local/state")) + "/stylishshell/recordings"
    property bool running: false
    property string lastFile: ""
    property string error: ""

    function start() {
        if (root.running) return;
        const stamp = Qt.formatDateTime(new Date(), "yyyyMMdd-HHmmss");
        root.lastFile = root.dir + "/capture-" + stamp + ".mp4";
        root.error = "";
        Quickshell.execDetached(["mkdir", "-p", root.dir]);
        startTimer.restart();
    }

    function stop() {
        if (rec.running) rec.running = false;
        root.running = false;
    }

    function toggle() { root.running ? root.stop() : root.start(); }

    Timer {
        id: startTimer
        interval: 180
        onTriggered: {
            rec.command = ["gpu-screen-recorder", "-w", "screen", "-f", "60", "-a", "default_output", "-o", root.lastFile];
            rec.running = true;
            root.running = true;
        }
    }

    Process {
        id: rec
        running: false
        stderr: StdioCollector {
            onStreamFinished: if (this.text.trim()) root.error = this.text.trim()
        }
        onExited: (code, status) => {
            root.running = false;
            if (code !== 0 && !root.error) root.error = "recorder exited with " + code;
        }
    }
}
