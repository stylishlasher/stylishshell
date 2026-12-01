pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Cloudflare WARP: статус и подключение через warp-cli.
// Опрос — только когда панель видима; connect/disconnect по действию.
Item {
    id: root

    property bool active: false
    property bool available: false
    property bool connected: false
    property bool busy: false
    property string statusText: "unknown"
    property string error: ""

    function refresh() {
        if (!root.active && !root.busy) return;
        if (!statusProc.running) statusProc.running = true;
    }

    function _parse(text) {
        const t = String(text || "").trim();
        if (!t) return;
        root.available = true;
        const lower = t.toLowerCase();
        if (lower.indexOf("connected") !== -1 && lower.indexOf("disconnected") === -1) {
            root.connected = true;
            root.statusText = "connected";
        } else if (lower.indexOf("disconnected") !== -1) {
            root.connected = false;
            root.statusText = "disconnected";
        } else if (lower.indexOf("unable") !== -1 || lower.indexOf("registration") !== -1) {
            root.connected = false;
            root.statusText = "registration needed";
        } else {
            root.statusText = t.split("\n")[0].replace("Status update:", "").trim().toLowerCase();
        }
    }

    function toggle() {
        if (root.busy) return;
        root.error = "";
        root.busy = true;
        actionProc.command = ["warp-cli", root.connected ? "disconnect" : "connect"];
        actionProc.running = true;
    }

    onActiveChanged: if (root.active) root.refresh()

    Component.onCompleted: {
        // один раз при старте, чтобы плитка не была пустой
        root.available = false;
    }

    Process {
        id: statusProc
        command: ["warp-cli", "status"]
        stdout: StdioCollector {
            onStreamFinished: root._parse(this.text)
        }
        stderr: StdioCollector {
            onStreamFinished: {
                if (this.text.trim()) root.error = this.text.trim();
            }
        }
        onExited: (code, status) => {
            if (code !== 0) root.available = false;
        }
    }

    Process {
        id: actionProc
        command: ["warp-cli", "connect"]
        stdout: StdioCollector {
            onStreamFinished: {
                if (this.text.trim()) root.statusText = this.text.trim().toLowerCase();
            }
        }
        stderr: StdioCollector {
            onStreamFinished: {
                if (this.text.trim()) root.error = this.text.trim();
            }
        }
        onExited: (code, status) => {
            root.busy = false;
            if (code !== 0 && !root.error) root.error = "warp-cli exited with code " + code;
            root.refresh();
        }
    }

    Timer {
        running: root.active && !root.busy
        interval: 5000
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }
}
