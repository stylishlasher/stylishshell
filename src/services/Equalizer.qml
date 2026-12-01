pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Управление serpantinum-audio: пресеты эквалайзера через ctl.
Item {
    id: root

    property bool active: false
    property bool available: false
    property bool engine: false
    property string lastError: ""
    property string preset: "flat"

    readonly property var presets: ({
        flat:  { name: "Flat",   gains: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0] },
        bass:  { name: "Bass",   gains: [6, 5, 4, 2, 0, 0, -1, -1, 0, 0] },
        vocal: { name: "Vocal",  gains: [-2, 0, 2, 4, 4, 2, 1, 0, -1, -2] },
        night: { name: "Night",  gains: [-4, -2, 0, 1, 2, 2, 1, 0, -1, -3] }
    })

    function refresh() {
        if (!detect.running) detect.running = true;
        if (root.available && !ping.running) ping.running = true;
    }

    function setPreset(name) {
        const p = root.presets[name];
        if (!p) return;
        root.preset = name;
        if (!root.engine) return;
        apply.command = ["serpantinum-audio", "ctl", "eq"].concat(p.gains.map(v => String(v)));
        apply.running = true;
    }

    onActiveChanged: if (root.active) root.refresh()

    Process {
        id: detect
        command: ["bash", "-c", "command -v serpantinum-audio"]
        stdout: StdioCollector {
            onStreamFinished: {
                root.available = this.text.trim() !== "";
                if (root.available && !ping.running) ping.running = true;
            }
        }
    }

    Process {
        id: ping
        command: ["serpantinum-audio", "ctl", "ping"]
        onExited: (code, status) => root.engine = code === 0
    }

    Process {
        id: apply
        command: ["serpantinum-audio", "ctl", "eq", "0", "0", "0", "0", "0", "0", "0", "0", "0", "0"]
        stderr: StdioCollector {
            onStreamFinished: if (this.text.trim()) root.lastError = this.text.trim()
        }
        onExited: (code, status) => {
            if (code !== 0) {
                root.engine = false;
                if (!root.lastError) root.lastError = "engine not running";
            }
        }
    }
}
