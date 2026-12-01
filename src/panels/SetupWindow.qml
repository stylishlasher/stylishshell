import QtQuick
import Qt5Compat.GraphicalEffects
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import "../theme"
import "../components"
import "../services"
import "../settings/schema.js" as Schema

// Первоначальная настройка: тема, обои, бар и ширина сайдбара.
// Вызов: bin/stylishshell-setup или qs ipc call setup open.
PanelWindow {
    id: root

    required property var screenData
    property var layout: null

    readonly property real s: root.layout ? root.layout.scale : 1
    readonly property int f: root.layout ? root.layout.f : 0
    readonly property int barH: root.layout ? root.layout.barHeight : 40
    readonly property bool open: ShellState.setupOpen

    property real progress: root.open ? 1 : 0
    Behavior on progress { NumberAnimation { duration: Motion.duration(Motion.normal); easing.type: Easing.BezierSpline; easing.bezierCurve: Motion.emphasizedDecelerate } }

    function px(value) { return Math.round(value * root.s); }

    screen: root.screenData
    anchors { top: true; left: true }
    margins.top: root.f + root.barH
    margins.left: root.f + Math.round(((root.layout ? root.layout.innerWidth : 1920) - root.implicitWidth) / 2)
    implicitWidth: root.px(720)
    implicitHeight: root.px(430)
    color: "transparent"
    visible: root.open || root.progress > 0.001
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "stylishshell-setup"
    focusable: root.open
    WlrLayershell.keyboardFocus: root.open ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None


    IpcHandler {
        target: "setup"
        function toggle(): void { ShellState.setSetupOpen(!ShellState.setupOpen); }
        function open(): void { ShellState.setSetupOpen(true); }
        function close(): void { ShellState.setSetupOpen(false); }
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
            anchors.margins: root.px(24)
            spacing: root.px(14)

            Row {
                width: parent.width
                spacing: root.px(12)

                Rectangle {
                    width: root.px(46); height: width; radius: Tokens.radius12
                    color: MaterialTheme.surfaceContainerHigh
                    Image {
                        anchors.fill: parent; anchors.margins: root.px(9)
                        source: Distro.loaded ? Quickshell.iconPath(Distro.iconName, "application-x-executable") : ""
                        sourceSize.width: root.px(30) * 2
                        sourceSize.height: root.px(30) * 2
                        fillMode: Image.PreserveAspectFit
                        asynchronous: true
                        layer.enabled: true
                        layer.effect: ColorOverlay { color: MaterialTheme.primary }
                    }
                }

                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: root.px(2)
                    Text {
                        text: "Welcome to StylishShell"
                        font.family: Tokens.fontUi
                        font.pixelSize: root.px(20)
                        font.weight: Font.DemiBold
                        color: MaterialTheme.surfaceInk
                    }
                    Lb {
                        text: Distro.name || "SIGNAL · Material You"
                        px: root.px(9)
                        color: MaterialTheme.surfaceVariantInk
                    }
                }

                Item { width: Math.max(0, parent.width - root.px(560)); height: 1 }

            }

            Rectangle { width: parent.width; height: 1; color: MaterialTheme.outlineVariant; opacity: 0.6 }

            // theme
            Row {
                width: parent.width
                spacing: root.px(10)
                Lb { width: root.px(120); anchors.verticalCenter: parent.verticalCenter; text: "theme"; px: root.px(9) }
                Row {
                    spacing: root.px(6)
                    Repeater {
                        model: ["dark", "light"]
                        Rectangle {
                            required property string modelData
                            width: themeLabel.implicitWidth + root.px(22); height: root.px(28); radius: height / 2
                            color: Settings.get("appearance.mode") === modelData ? MaterialTheme.primaryContainer : MaterialTheme.surfaceContainerHigh
                            border.width: 1
                            border.color: Settings.get("appearance.mode") === modelData ? MaterialTheme.primary : MaterialTheme.outlineVariant
                            Lb { id: themeLabel; anchors.centerIn: parent; text: modelData; px: root.px(8); color: Settings.get("appearance.mode") === modelData ? MaterialTheme.primaryContainerInk : MaterialTheme.surfaceVariantInk }
                            HoverHandler { cursorShape: Qt.PointingHandCursor }
                            TapHandler { onTapped: Settings.set("appearance.mode", modelData) }
                        }
                    }
                }
            }

            Row {
                width: parent.width
                spacing: root.px(10)
                Lb { width: root.px(120); anchors.verticalCenter: parent.verticalCenter; text: "colors"; px: root.px(9) }
                Flow {
                    width: parent.width - root.px(130)
                    spacing: root.px(6)
                    height: implicitHeight
                    Repeater {
                        model: Schema.entry("appearance.scheme").values
                        Rectangle {
                            required property string modelData
                            width: schemeLabel.implicitWidth + root.px(18); height: root.px(26); radius: height / 2
                            color: Settings.get("appearance.scheme") === modelData ? MaterialTheme.secondaryContainer : MaterialTheme.surfaceContainerHigh
                            border.width: 1
                            border.color: Settings.get("appearance.scheme") === modelData ? MaterialTheme.secondary : MaterialTheme.outlineVariant
                            Lb { id: schemeLabel; anchors.centerIn: parent; text: Settings.labelFor("appearance.scheme", modelData); px: root.px(8); color: MaterialTheme.surfaceVariantInk }
                            HoverHandler { cursorShape: Qt.PointingHandCursor }
                            TapHandler { onTapped: Settings.set("appearance.scheme", modelData) }
                        }
                    }
                }
            }

            // wallpaper strip
            Row {
                width: parent.width
                spacing: root.px(10)
                Lb { width: root.px(120); anchors.verticalCenter: parent.verticalCenter; text: "wallpaper"; px: root.px(9) }
                Row {
                    spacing: root.px(8)
                    Repeater {
                        model: Wallpapers.shown.slice(0, 5)
                        Rectangle {
                            required property var modelData
                            width: root.px(86); height: root.px(54); radius: Tokens.radius6
                            color: MaterialTheme.surfaceContainerHigh
                            border.width: Wallpapers.current === modelData.path ? 2 : 1
                            border.color: Wallpapers.current === modelData.path ? MaterialTheme.primary : MaterialTheme.outlineVariant
                            clip: true
                            Image {
                                anchors.fill: parent
                                source: "file://" + (modelData.thumb || modelData.path)
                                sourceSize.width: root.px(172)
                                sourceSize.height: root.px(108)
                                fillMode: Image.PreserveAspectCrop
                                asynchronous: true
                            }
                            HoverHandler { cursorShape: Qt.PointingHandCursor }
                            TapHandler { onTapped: Wallpapers.apply(modelData.path) }
                        }
                    }
                }
            }

            // bar + sidebar
            Row {
                width: parent.width
                spacing: root.px(10)
                Lb { width: root.px(120); anchors.verticalCenter: parent.verticalCenter; text: "bar"; px: root.px(9) }
                Row {
                    spacing: root.px(6)
                    Repeater {
                        model: ["full", "island"]
                        Rectangle {
                            required property string modelData
                            width: barLabel.implicitWidth + root.px(22); height: root.px(28); radius: height / 2
                            color: Settings.get("bar.mode") === modelData ? MaterialTheme.primaryContainer : MaterialTheme.surfaceContainerHigh
                            border.width: 1
                            border.color: Settings.get("bar.mode") === modelData ? MaterialTheme.primary : MaterialTheme.outlineVariant
                            Lb { id: barLabel; anchors.centerIn: parent; text: modelData; px: root.px(8); color: Settings.get("bar.mode") === modelData ? MaterialTheme.primaryContainerInk : MaterialTheme.surfaceVariantInk }
                            HoverHandler { cursorShape: Qt.PointingHandCursor }
                            TapHandler { onTapped: Settings.set("bar.mode", modelData) }
                        }
                    }
                }
                Item { width: Math.max(0, parent.width - root.px(430)); height: 1 }
                Lb { anchors.verticalCenter: parent.verticalCenter; text: "sidebar"; px: root.px(9) }
                Rectangle {
                    width: root.px(30); height: root.px(28); radius: Tokens.radius6
                    color: MaterialTheme.surfaceContainerHigh
                    Symbol { anchors.centerIn: parent; text: "remove"; px: root.px(14); color: MaterialTheme.surfaceVariantInk }
                    HoverHandler { cursorShape: Qt.PointingHandCursor }
                    TapHandler { onTapped: Settings.set("sidebar.width", Settings.get("sidebar.width") - 20) }
                }
                Lb { anchors.verticalCenter: parent.verticalCenter; text: Settings.get("sidebar.width") + " px"; px: root.px(9); color: MaterialTheme.surfaceInk }
                Rectangle {
                    width: root.px(30); height: root.px(28); radius: Tokens.radius6
                    color: MaterialTheme.surfaceContainerHigh
                    Symbol { anchors.centerIn: parent; text: "add"; px: root.px(14); color: MaterialTheme.surfaceVariantInk }
                    HoverHandler { cursorShape: Qt.PointingHandCursor }
                    TapHandler { onTapped: Settings.set("sidebar.width", Settings.get("sidebar.width") + 20) }
                }
            }

            Text {
                width: parent.width
                text: "Everything is live — change colors, wallpapers and the bar now. You can reopen this from the launcher or bin/stylishshell-setup."
                wrapMode: Text.WordWrap
                font.family: Tokens.fontUi
                font.pixelSize: root.px(11)
                color: MaterialTheme.surfaceVariantInk
            }

            Item { width: 1; height: 1 }

            Row {
                anchors.right: parent.right
                spacing: root.px(8)

                Rectangle {
                    width: root.px(92); height: root.px(36); radius: Tokens.radius12
                    color: skipHover.hovered ? MaterialTheme.surfaceContainerHigh : "transparent"
                    Lb { anchors.centerIn: parent; text: "later"; px: root.px(9) }
                    HoverHandler { id: skipHover; cursorShape: Qt.PointingHandCursor }
                    TapHandler { onTapped: ShellState.setSetupOpen(false) }
                }
                Rectangle {
                    width: root.px(130); height: root.px(36); radius: Tokens.radius12
                    color: MaterialTheme.primary
                    Text {
                        anchors.centerIn: parent
                        text: "start using"
                        font.family: Tokens.fontUi
                        font.pixelSize: root.px(12)
                        font.weight: Font.Medium
                        color: MaterialTheme.primaryInk
                    }
                    HoverHandler { cursorShape: Qt.PointingHandCursor }
                    TapHandler { onTapped: ShellState.setSetupOpen(false) }
                }
            }
        }
    }
}
