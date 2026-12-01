pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import "../theme"

// Новогодний режим: состояние, общий такт и производные акценты.
// Визуальные слои — SnowLayer, FestiveGarland, FestiveFrameDecor.
Item {
    id: root

    property bool enabled: false
    property bool snow: true
    property bool decorations: true
    property string intensity: "soft"
    property bool autoSeason: false

    readonly property color holly: MaterialTheme.tertiary
    readonly property color crimson: MaterialTheme.error
    readonly property color gold: MaterialTheme.secondary
    readonly property color ice: MaterialTheme.primary
    readonly property color snowWhite: "#FBFDFF"
    readonly property color snowShade: "#C9D8EE"

    property real time: 0

    function toggle() { root.enabled = !root.enabled; }
    function on() { root.enabled = true; }
    function off() { root.enabled = false; }

    IpcHandler {
        target: "festive"
        function toggle(): void { root.toggle(); }
        function enable(): void { root.on(); }
        function disable(): void { root.off(); }
    }

    Timer {
        interval: 33
        repeat: true
        running: root.enabled && (root.snow || root.decorations) && !Motion.reduce
        onTriggered: root.time += 0.033
    }
}
