import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.UPower
import "../theme"
import "../components"
import "../services"
import "."

// Taskbar игрового overlay: иконки виджетов, время, батарея, Game Mode, закрыть.
// Геометрия и порядок — как в end-4; часы остаются dot-matrix.
PanelWindow {
    id: root
    required property var screenData
    property var layout: null

    readonly property real s: root.layout ? root.layout.scale : 1
    screen: root.screenData
    anchors { top: true; left: true }
    margins.top: Math.round(24 * root.s)
    margins.left: Math.round(((root.screenData ? root.screenData.width : 1920) - root.implicitWidth) / 2)
    implicitHeight: Math.round(52 * root.s)
    implicitWidth: content.implicitWidth + Math.round(16 * root.s)
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "stylishshell-game-taskbar"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    visible: ShellState.gameOpen

    property real reveal: 1

    Connections {
        target: ShellState
        function onGameOpenChanged() {
            if (ShellState.gameOpen) { root.reveal = 0; taskbarReveal.restart(); }
            else root.reveal = 1;
        }
    }

    NumberAnimation {
        id: taskbarReveal
        target: root
        property: "reveal"
        from: 0
        to: 1
        duration: Motion.duration(Motion.normal)
        easing.type: Easing.BezierSpline
        easing.bezierCurve: Motion.emphasizedDecelerate
    }

    SystemClock { id: clock; precision: SystemClock.Minutes }

    Rectangle {
        anchors.fill: parent
        radius: Tokens.radius18
        opacity: 0.4 + 0.6 * root.reveal
        transform: Translate { y: (1 - root.reveal) * -Math.round(8 * root.s) }
        color: MaterialTheme.surfaceContainer
        border.width: 1
        border.color: MaterialTheme.outlineVariant

        Row {
            id: content
            anchors.centerIn: parent
            spacing: Math.round(6 * root.s)

            Row {
                spacing: Math.round(4 * root.s)
                Repeater {
                    model: GameStore.available
                    Rectangle {
                        required property var modelData
                        width: Math.round(32 * root.s)
                        height: width
                        radius: Math.round(9 * root.s)
                        color: GameStore.isOpen(modelData.id) ? MaterialTheme.secondaryContainer : "transparent"

                        Symbol {
                            anchors.centerIn: parent
                            text: modelData.glyph
                            px: Math.round(19 * root.s)
                            filled: GameStore.isOpen(modelData.id)
                            color: GameStore.isOpen(modelData.id) ? MaterialTheme.secondaryContainerInk : MaterialTheme.surfaceVariantInk
                        }
                        HoverHandler { cursorShape: Qt.PointingHandCursor }
                        TapHandler { onTapped: GameStore.toggle(modelData.id) }
                    }
                }
            }

            Rectangle { width: 1; height: Math.round(26 * root.s); color: MaterialTheme.outlineVariant }

            Num {
                anchors.verticalCenter: parent.verticalCenter
                text: Qt.formatTime(clock.date, "HH:mm")
                font.pixelSize: Math.round(22 * root.s)
                color: MaterialTheme.surfaceInk
            }

            Rectangle { width: 1; height: Math.round(26 * root.s); color: MaterialTheme.outlineVariant }

            Row {
                anchors.verticalCenter: parent.verticalCenter
                spacing: Math.round(3 * root.s)
                Symbol {
                    anchors.verticalCenter: parent.verticalCenter
                    text: UPower.displayDevice && UPower.displayDevice.state === UPowerDeviceState.Charging ? "bolt" : "battery_android_full"
                    px: Math.round(18 * root.s)
                    color: MaterialTheme.surfaceVariantInk
                }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: UPower.displayDevice ? Math.round(UPower.displayDevice.percentage * 100) + "%" : "—"
                    font.family: Tokens.fontMono
                    font.pixelSize: Math.round(11 * root.s)
                    color: MaterialTheme.surfaceInk
                }
            }

            Rectangle { width: 1; height: Math.round(26 * root.s); color: MaterialTheme.outlineVariant }

            Rectangle {
                width: Math.round(32 * root.s); height: width; radius: Math.round(9 * root.s)
                color: GameMode.enabled ? MaterialTheme.primaryContainer : "transparent"
                Symbol {
                    anchors.centerIn: parent
                    text: "sports_esports"
                    px: Math.round(19 * root.s)
                    filled: GameMode.enabled
                    color: GameMode.enabled ? MaterialTheme.primaryContainerInk : MaterialTheme.surfaceVariantInk
                }
                HoverHandler { cursorShape: Qt.PointingHandCursor }
                TapHandler { onTapped: GameMode.toggle() }
            }

        }
    }
}
