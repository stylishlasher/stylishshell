pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import "../theme"
import "../compositor"
import "."

// Игровой режим: DND + reduced motion внутри SIGNAL + blur/animations/shadows Hyprland.
// Перед изменением читаем реальные значения и восстанавливаем их точно.
Item {
    id: root

    property bool enabled: false
    property bool pending: false
    property string error: ""

    property bool prevBlur: true
    property bool prevAnimations: true
    property bool prevShadows: false
    property int prevRounding: 12
    property bool prevDnd: false
    property bool prevReduce: false

    readonly property string stateText: root.enabled ? "on" : "off"

    function toggle() {
        if (root.enabled) root.disable();
        else root.enable();
    }

    function enable() {
        if (root.enabled || root.pending) return;
        root.pending = true;
        root.prevDnd = Notifications.dnd;
        root.prevReduce = Motion.reduce;
        if (Compositor.isHyprland) readOptions.running = true;
        else finishEnable();
    }

    function finishEnable() {
        root.enabled = true;
        root.pending = false;
        Notifications.dnd = true;
        Motion.reduce = true;
        Tokens.square = true;
        if (Compositor.isHyprland) root.apply(false, false, false, 0);
    }

    function disable() {
        if (!root.enabled) return;
        root.enabled = false;
        root.pending = false;
        Notifications.dnd = root.prevDnd;
        Motion.reduce = root.prevReduce;
        Tokens.square = false;
        if (Compositor.isHyprland) root.apply(root.prevBlur, root.prevAnimations, root.prevShadows, root.prevRounding);
    }

    function off() {
        if (root.enabled) root.disable();
    }

    function apply(blur, animations, shadows, rounding) {
        const b = blur ? "true" : "false";
        const a = animations ? "true" : "false";
        const s = shadows ? "true" : "false";
        const r = Math.max(0, Math.round(rounding || 0));
        applyProc.command = [
            "hyprctl", "eval",
            "hl.config({ decoration = { rounding = " + r + ", blur = { enabled = " + b + " }, shadow = { enabled = " + s + " } }, animations = { enabled = " + a + " } })"
        ];
        applyProc.running = true;
    }

    function _parseOptions(text) {
        try {
            const lines = String(text).trim().split("\n");
            if (lines.length >= 3) {
                root.prevBlur = JSON.parse(lines[0]).bool === true;
                root.prevAnimations = JSON.parse(lines[1]).bool === true;
                root.prevShadows = JSON.parse(lines[2]).bool === true;
            }
            if (lines.length >= 4) {
                const r = JSON.parse(lines[3]);
                root.prevRounding = r.int !== undefined ? r.int : (r.value !== undefined ? r.value : 12);
            }
        } catch (e) {
            root.error = "could not read compositor options";
        }
        finishEnable();
    }

    Process {
        id: readOptions
        command: ["bash", "-c",
            "hyprctl getoption decoration:blur:enabled -j; hyprctl getoption animations:enabled -j; hyprctl getoption decoration:shadow:enabled -j; hyprctl getoption decoration:rounding -j"]
        stdout: StdioCollector {
            onStreamFinished: root._parseOptions(this.text)
        }
        onExited: (code, status) => {
            if (code !== 0 && root.pending) {
                root.error = "compositor options unavailable";
                root.finishEnable();
            }
        }
    }

    Process {
        id: applyProc
        command: ["hyprctl", "eval", "hl.config({})"]
        stderr: StdioCollector {
            onStreamFinished: if (this.text.trim()) root.error = this.text.trim()
        }
        onExited: (code, status) => {
            if (code !== 0 && !root.error) root.error = "hyprctl eval failed";
        }
    }
}
