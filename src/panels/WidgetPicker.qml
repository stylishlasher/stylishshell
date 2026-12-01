import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import "../theme"
import "../components"
import "../services"
import "../widgets"

// Добавление виджетов на рабочий стол (пикер в духе Serpantinum).
PanelWindow {
    id: root

    required property var screenData
    property var layout: null

    readonly property real s: root.layout ? root.layout.scale : 1
    readonly property int f: root.layout ? root.layout.f : 0
    readonly property int barH: root.layout ? root.layout.barHeight : 40
    readonly property int leftInset: (ShellState.sidebarOpen && ShellState.sidebarSide !== "right" && root.layout) ? root.layout.sidebarWidth : 0
    readonly property bool open: ShellState.widgetPickerOpen

    property real progress: root.open ? 1 : 0
    Behavior on progress { NumberAnimation { duration: Motion.duration(Motion.normal); easing.type: Easing.BezierSpline; easing.bezierCurve: Motion.emphasizedDecelerate } }

    readonly property var glyphs: ({
        clock: "schedule",
        weather: "partly_cloudy_day",
        player: "play_circle",
        system: "monitor_heart",
        calendar: "calendar_month",
        notes: "note_stack",
        todo: "checklist",
        pomodoro: "timer",
        battery: "battery_full",
        visualizer: "graphic_eq",
        lyrics: "lyrics",
        equalizer: "tune"
    })

    function px(value) { return Math.round(value * root.s); }

    screen: root.screenData
    anchors { top: true; left: true }
    margins.top: root.f + root.barH
    margins.left: root.f + root.leftInset + root.px(20)
    implicitWidth: root.px(660)
    implicitHeight: root.px(480)
    color: "transparent"
    visible: root.open || root.progress > 0.001
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "stylishshell-widget-picker"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    IpcHandler {
        target: "widgetpicker"
        function toggle(): void { ShellState.setWidgetPicker(!ShellState.widgetPickerOpen); }
        function open(): void { ShellState.setWidgetPicker(true); }
        function close(): void { ShellState.setWidgetPicker(false); }
    }

    Rectangle {
        anchors.fill: parent
        topLeftRadius: 0
        topRightRadius: 0
        bottomLeftRadius: Tokens.radius18
        bottomRightRadius: Tokens.radius18
        color: MaterialTheme.surfaceContainer
        clip: true
        y: (1 - root.progress) * -height

        Column {
            anchors.fill: parent
            anchors.margins: root.px(20)
            spacing: root.px(12)

            Row {
                width: parent.width
                spacing: root.px(8)

                Symbol { anchors.verticalCenter: parent.verticalCenter; text: "add_box"; px: root.px(19); color: MaterialTheme.primary }
                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: root.px(1)
                    Text {
                        text: "Add widget"
                        font.family: Tokens.fontUi
                        font.pixelSize: root.px(18)
                        font.weight: Font.DemiBold
                        color: MaterialTheme.surfaceInk
                    }
                    Lb { text: "click a widget to place it on the desktop" ; px: root.px(8) }
                }

                Item { width: Math.max(0, parent.width - root.px(420)); height: 1 }

            }

            Rectangle { width: parent.width; height: 1; color: MaterialTheme.outlineVariant; opacity: 0.6 }

            Grid {
                width: parent.width
                columns: 3
                spacing: root.px(8)

                Repeater {
                    model: WidgetStore.types

                    Rectangle {
                        id: tile
                        required property string modelData
                        width: (parent.width - parent.spacing * 2) / 3
                        height: root.px(76)
                        radius: Tokens.radius12
                        color: tileHover.hovered ? MaterialTheme.surfaceContainerHighest : MaterialTheme.surfaceContainerHigh
                        border.width: 1
                        border.color: MaterialTheme.outlineVariant

                        Row {
                            anchors.fill: parent
                            anchors.margins: root.px(12)
                            spacing: root.px(10)

                            Rectangle {
                                width: root.px(36); height: width; radius: Tokens.radius6
                                anchors.verticalCenter: parent.verticalCenter
                                color: MaterialTheme.surfaceContainer
                                Symbol {
                                    anchors.centerIn: parent
                                    text: root.glyphs[tile.modelData] || "widgets"
                                    px: root.px(20)
                                    color: MaterialTheme.primary
                                }
                            }

                            Column {
                                anchors.verticalCenter: parent.verticalCenter
                                spacing: root.px(1)
                                Text {
                                    text: WidgetStore.meta[tile.modelData] ? WidgetStore.meta[tile.modelData].name : tile.modelData
                                    font.family: Tokens.fontUi
                                    font.pixelSize: root.px(13)
                                    font.weight: Font.Medium
                                    color: MaterialTheme.surfaceInk
                                }
                                Lb {
                                    text: WidgetStore.meta[tile.modelData]
                                        ? WidgetStore.meta[tile.modelData].w + "×" + WidgetStore.meta[tile.modelData].h
                                        : ""
                                    px: root.px(8)
                                    color: MaterialTheme.surfaceVariantInk
                                }
                            }

                            Item { width: Math.max(0, parent.width - root.px(150)); height: 1 }
                            Symbol {
                                anchors.verticalCenter: parent.verticalCenter
                                text: "add"
                                px: root.px(18)
                                color: MaterialTheme.primary
                            }
                        }

                        HoverHandler { id: tileHover; cursorShape: Qt.PointingHandCursor }
                        TapHandler { onTapped: WidgetStore.add(tile.modelData) }
                    }
                }
            }

            Item { width: 1; height: 1 }

            Row {
                anchors.right: parent.right
                spacing: root.px(8)

                Rectangle {
                    width: root.px(100); height: root.px(34); radius: Tokens.radius12
                    color: MaterialTheme.surfaceContainerHigh
                    Lb { anchors.centerIn: parent; text: "edit mode"; px: root.px(8) }
                    HoverHandler { cursorShape: Qt.PointingHandCursor }
                    TapHandler { onTapped: ShellState.widgetsEditing = !ShellState.widgetsEditing }
                }
                Rectangle {
                    width: root.px(90); height: root.px(34); radius: Tokens.radius12
                    color: MaterialTheme.primary
                    Text {
                        anchors.centerIn: parent
                        text: "done"
                        font.family: Tokens.fontUi
                        font.pixelSize: root.px(12)
                        font.weight: Font.Medium
                        color: MaterialTheme.primaryInk
                    }
                    HoverHandler { cursorShape: Qt.PointingHandCursor }
                    TapHandler { onTapped: ShellState.setWidgetPicker(false) }
                }
            }
        }
    }
}
