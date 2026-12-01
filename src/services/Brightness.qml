pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Яркость через brightnessctl; опрос только когда панель видима.
Item {
    id: root

    property real value: 0.5
    property bool available: false
    property bool active: false
    property string device: ""

    function refresh() {
        if (!get.running) get.running = true;
    }

    function setValue(v) {
        const next = Math.max(0.01, Math.min(1, v));
        root.value = next;
        if (!root.available) return;
        setter.command = ["brightnessctl", "set", Math.round(next * 100) + "%"];
        if (!setter.running) setter.running = true;
    }

    onActiveChanged: if (root.active) root.refresh()
    Component.onCompleted: root.refresh()

    Process {
        id: get
        command: ["brightnessctl", "-m"]
        stdout: StdioCollector {
            onStreamFinished: {
                const line = this.text.trim().split("\n")[0] || "";
                const parts = line.split(",");
                if (parts.length >= 4) {
                    root.device = parts[0];
                    const pct = parseFloat(parts[3].replace("%", ""));
                    if (!isNaN(pct)) {
                        root.value = Math.max(0, Math.min(1, pct / 100));
                        root.available = true;
                    }
                }
            }
        }
        onExited: (code, status) => { if (code !== 0) root.available = false; }
    }

    Process {
        id: setter
        command: ["brightnessctl", "set", "50%"]
        onExited: (code, status) => { root.refresh(); }
    }

    Timer {
        running: root.active
        interval: 2000
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }
}
