import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import "../theme"
import "../components"
import "../services"

// Игровой overlay: прицел click-through, HUD, микшер приложений, запись, Game Mode.
PanelWindow {
    id: root

    required property var screenData
    property var layout: null
    property string crosshairStyle: "cross"
    property int crosshairSize: 34

    readonly property real s: root.layout ? root.layout.scale : 1
    readonly property bool open: ShellState.gameOpen
    property real progress: root.open ? 1 : 0
    Behavior on progress {
        NumberAnimation {
            duration: Motion.duration(Motion.fast)
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Motion.emphasizedDecelerate
        }
    }

    function px(v) { return Math.round(v * root.s); }

    screen: root.screenData
    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }
    color: "transparent"
    visible: root.open || root.progress > 0.001
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "stylishshell-game"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    mask: Region {
        regions: [
            Region { x: root.px(24); y: root.px(24); width: root.px(320); height: root.px(138) },
            Region { x: root.width - root.px(344); y: root.px(24); width: root.px(320); height: root.px(360) },
            Region { x: root.width / 2 - root.px(190); y: root.height - root.px(72); width: root.px(380); height: root.px(54) }
        ]
    }

    Binding {
        target: SysStats
        property: "active"
        value: root.visible
    }

    IpcHandler {
        target: "game"
        function toggle(): void { ShellState.gameOpen = !ShellState.gameOpen; }
        function open(): void { ShellState.gameOpen = true; }
        function close(): void { ShellState.gameOpen = false; }
        function record(): void { Recorder.toggle(); }
        function gameMode(): void { GameMode.toggle(); }
    }

    // crosshair
    Crosshair {
        anchors.centerIn: parent
        style: root.crosshairStyle
        size: root.px(root.crosshairSize)
        thickness: root.px(2)
        gap: root.px(6)
        color: MaterialTheme.primary
        opacity: root.progress
    }

    // HUD
    Rectangle {
        id: hud
        x: root.px(24)
        y: root.px(24)
        width: root.px(320)
        height: root.px(138)
        radius: Tokens.radius12
        color: MaterialTheme.alpha(MaterialTheme.surfaceContainer, 0.9)
        border.width: 1
        border.color: MaterialTheme.outlineVariant

        Column {
            anchors.fill: parent
            anchors.margins: root.px(12)
            spacing: root.px(5)

            Row {
                width: parent.width
                Lb { text: "game mode"; color: MaterialTheme.primary; px: root.px(9) }
                Item { width: Math.max(0, parent.width - 120); height: 1 }
                Lb { text: Recorder.running ? "recording" : "overlay"; color: Recorder.running ? MaterialTheme.error : MaterialTheme.surfaceVariantInk; px: root.px(9) }
            }

            Row {
                width: parent.width
                spacing: root.px(14)
                Num { text: Math.round(SysStats.cpu * 100) + "%"; font.pixelSize: root.px(28) }
                Num { text: Math.round(SysStats.mem * 100) + "%"; font.pixelSize: root.px(28) }
                Num { text: SysStats.cpuTemp > 0 ? Math.round(SysStats.cpuTemp) + "°" : "—"; font.pixelSize: root.px(28) }
            }

            Row {
                width: parent.width
                spacing: root.px(10)
                Lb { text: "cpu"; px: root.px(8) }
                Lb { text: "mem"; px: root.px(8) }
                Lb { text: "temp"; px: root.px(8) }
            }

            Row {
                spacing: root.px(8)
                SignalButton { label: "record"; selected: Recorder.running; danger: Recorder.running; onClicked: Recorder.toggle() }
                SignalButton { label: "game mode"; selected: GameMode.enabled; accent: true; onClicked: GameMode.toggle() }
            }
        }
    }

    // app mixer
    Rectangle {
        id: mixer
        x: root.width - width - root.px(24)
        y: root.px(24)
        width: root.px(320)
        height: Math.min(root.height - root.px(120), root.px(420))
        radius: Tokens.radius12
        color: MaterialTheme.alpha(MaterialTheme.surfaceContainer, 0.9)
        border.width: 1
        border.color: MaterialTheme.outlineVariant

        Column {
            anchors.fill: parent
            anchors.margins: root.px(12)
            spacing: root.px(8)

            Row {
                width: parent.width
                Lb { text: "app mixer"; color: MaterialTheme.primary; px: root.px(9) }
                Item { width: Math.max(0, parent.width - 100); height: 1 }
                Lb { text: Audio.streams.length + " streams"; px: root.px(9) }
            }

            Repeater {
                model: Audio.streams
                VolumeRow { required property var modelData; node: modelData; width: parent.width }
            }

            Text {
                visible: Audio.streams.length === 0
                text: "no application streams"
                font.family: Tokens.fontUi
                font.pixelSize: root.px(11)
                color: MaterialTheme.surfaceVariantInk
            }
        }
    }

    // bottom controls
    Rectangle {
        id: controls
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: root.px(18)
        width: row.width + root.px(24)
        height: root.px(42)
        radius: Tokens.radius12
        color: MaterialTheme.alpha(MaterialTheme.surfaceContainerHigh, 0.92)
        border.width: 1
        border.color: MaterialTheme.outlineVariant

        Row {
            id: row
            anchors.centerIn: parent
            spacing: root.px(6)
            SignalButton { label: "crosshair"; onClicked: root.crosshairStyle = root.crosshairStyle === "cross" ? "dot" : root.crosshairStyle === "dot" ? "circle" : "cross" }
            SignalButton { label: "smaller"; onClicked: root.crosshairSize = Math.max(16, root.crosshairSize - 4) }
            SignalButton { label: "bigger"; onClicked: root.crosshairSize = Math.min(80, root.crosshairSize + 4) }
            SignalButton { label: "close"; danger: true; onClicked: ShellState.gameOpen = false }
        }
    }
}
