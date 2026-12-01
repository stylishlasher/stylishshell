import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import "../theme"
import "../components"
import "../services"

// Шпаргалка по биндам: Super + / или F1.
PanelWindow {
    id: root

    required property var screenData
    property var layout: null

    readonly property real s: root.layout ? root.layout.scale : 1
    readonly property int f: root.layout ? root.layout.f : 0
    readonly property int barH: root.layout ? root.layout.barHeight : 40
    readonly property int leftInset: (ShellState.sidebarOpen && ShellState.sidebarSide !== "right" && root.layout) ? root.layout.sidebarWidth : 0
    readonly property bool open: ShellState.cheatsheetOpen

    readonly property var sections: [
        {
            title: "shell",
            rows: [
                { label: "Launcher", keys: ["Super + R", "Alt + Space"] },
                { label: "Emoji picker", keys: ["Super + ."] },
                { label: "Clipboard history", keys: ["Super + V"] },
                { label: "Sidebar", keys: ["Super + A"] },
                { label: "Overview", keys: ["Super + 0"] },
                { label: "Settings", keys: ["Super + U"] },
                { label: "Wallpapers", keys: ["Super + W"] },
                { label: "Power menu", keys: ["Super + Esc"] },
                { label: "Game overlay", keys: ["Super + Shift + G"] },
                { label: "Lock", keys: ["Super + L"] },
                { label: "Cheat sheet", keys: ["Super + /"] }
            ]
        },
        {
            title: "function row",
            rows: [
                { label: "Cheat sheet", keys: ["F1"] },
                { label: "Launcher", keys: ["F2"] },
                { label: "Sidebar", keys: ["F3"] },
                { label: "Overview", keys: ["F4"] },
                { label: "Settings", keys: ["F5"] },
                { label: "Wallpapers", keys: ["F6"] },
                { label: "Previous track", keys: ["F7"] },
                { label: "Play / pause", keys: ["F8"] },
                { label: "Next track", keys: ["F9"] },
                { label: "Screenshot", keys: ["F10"] },
                { label: "Fullscreen", keys: ["F11"] },
                { label: "Lock", keys: ["F12"] }
            ]
        },
        {
            title: "workspaces & windows",
            rows: [
                { label: "Scroll workspaces 1–9", keys: ["Super + wheel"] },
                { label: "Focus workspace", keys: ["Super + 1 … 9"] },
                { label: "Terminal", keys: ["Super + Return"] },
                { label: "Close window", keys: ["Super + Q"] }
            ]
        }
    ]

    property real progress: root.open ? 1 : 0
    Behavior on progress { NumberAnimation { duration: Motion.duration(Motion.normal); easing.type: Easing.BezierSpline; easing.bezierCurve: Motion.emphasizedDecelerate } }

    function px(value) { return Math.round(value * root.s); }

    screen: root.screenData
    anchors { top: true; left: true }
    margins.top: root.f + root.barH
    margins.left: root.f + root.leftInset + root.px(20)
    implicitWidth: root.px(820)
    implicitHeight: root.px(620)
    color: "transparent"
    visible: root.open || root.progress > 0.001
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "stylishshell-cheatsheet"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    IpcHandler {
        target: "cheatsheet"
        function toggle(): void { ShellState.setCheatsheet(!ShellState.cheatsheetOpen); }
        function open(): void { ShellState.setCheatsheet(true); }
        function close(): void { ShellState.setCheatsheet(false); }
    }

    Rectangle {
        anchors.fill: parent
        topLeftRadius: 0
        topRightRadius: 0
        bottomLeftRadius: Tokens.radius18
        bottomRightRadius: Tokens.radius18
        color: MaterialTheme.surfaceContainer
        border.width: 1
        border.color: MaterialTheme.outlineVariant
        clip: true
        opacity: root.progress
        y: (1 - root.progress) * -height

        Column {
            anchors.fill: parent
            anchors.margins: root.px(20)
            spacing: root.px(12)

            Row {
                width: parent.width
                spacing: root.px(10)
                Symbol { anchors.verticalCenter: parent.verticalCenter; text: "keyboard"; px: root.px(22); color: MaterialTheme.primary }
                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: root.px(1)
                    Text {
                        text: "Cheat sheet"
                        font.family: Tokens.fontUi
                        font.pixelSize: root.px(20)
                        font.weight: Font.DemiBold
                        color: MaterialTheme.surfaceInk
                    }
                    Lb { text: "Super + / toggles · F1–F12 work from the keyboard" ; px: root.px(8) }
                }
            }

            Rectangle { width: parent.width; height: 1; color: MaterialTheme.outlineVariant; opacity: 0.6 }

            Flickable {
                width: parent.width
                height: parent.height - root.px(64)
                contentHeight: content.implicitHeight
                clip: true
                boundsBehavior: Flickable.StopAtBounds

                Column {
                    id: content
                    width: parent.width
                    spacing: root.px(14)

                    Repeater {
                        model: root.sections

                        Column {
                            id: section
                            required property var modelData
                            width: content.width
                            spacing: 0

                            Lb {
                                text: modelData.title
                                color: MaterialTheme.primary
                                px: root.px(9)
                                leftPadding: root.px(2)
                                bottomPadding: root.px(4)
                            }

                            Repeater {
                                model: section.modelData.rows

                                Item {
                                    required property var modelData
                                    required property int index
                                    width: section.width
                                    height: root.px(34)

                                    Rectangle {
                                        anchors.fill: parent
                                        radius: Tokens.radius6
                                        color: rowHover.hovered ? MaterialTheme.surfaceContainerHigh : "transparent"
                                        Behavior on color { ColorAnimation { duration: Motion.duration(Motion.fast) } }
                                    }

                                    Row {
                                        anchors.fill: parent
                                        anchors.leftMargin: root.px(10)
                                        anchors.rightMargin: root.px(10)
                                        spacing: root.px(8)

                                        Lb {
                                            width: parent.width - keyFlow.width - root.px(10)
                                            anchors.verticalCenter: parent.verticalCenter
                                            text: modelData.label
                                            px: root.px(9)
                                            color: MaterialTheme.surfaceInk
                                        }

                                        Flow {
                                            id: keyFlow
                                            width: root.px(330)
                                            height: implicitHeight
                                            anchors.verticalCenter: parent.verticalCenter
                                            spacing: root.px(6)
                                            Repeater {
                                                model: modelData.keys
                                                Rectangle {
                                                    required property string modelData
                                                    width: keyLabel.implicitWidth + root.px(16)
                                                    height: root.px(26)
                                                    radius: Tokens.radius6
                                                    color: MaterialTheme.surfaceContainerHigh
                                                    border.width: 1
                                                    border.color: MaterialTheme.outlineVariant
                                                    Lb {
                                                        id: keyLabel
                                                        anchors.centerIn: parent
                                                        text: modelData
                                                        px: root.px(8)
                                                        color: MaterialTheme.surfaceVariantInk
                                                    }
                                                }
                                            }
                                        }
                                    }

                                    HoverHandler { id: rowHover }
                                }
                            }

                            Rectangle {
                                width: parent.width
                                height: 1
                                color: MaterialTheme.outlineVariant
                                opacity: 0.4
                            }
                        }
                    }
                }
            }
        }
    }
}
