import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import "../theme"
import "../components"
import "."

// Живой probe слоя Compositor: мониторы, воркспейсы, окна, активный фокус,
// возможности бэкенда. Запуск: STYLISHSHELL_VIEW=compositor qs -p src
PanelWindow {
    id: root

    property var screenData: null
    screen: root.screenData
    property bool showAllWindows: true

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "stylishshell-compositor-probe"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    IpcHandler {
        target: "compositorProbe"
        function close(): void { Qt.quit(); }
        function refresh(): void { Compositor.refresh(); }
        function focusCurrent(): void {
            if (Compositor.activeWorkspace) Compositor.focusWorkspace(Compositor.activeWorkspace.id);
        }
    }

    Rectangle {
        anchors.fill: parent
        color: MaterialTheme.surfaceContainerLowest
    }

    Stage {
        id: stage
        screen: root.screen

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: Tokens.space32
            spacing: Tokens.space16

            // header
            Item {
                Layout.fillWidth: true
                Layout.preferredHeight: 76

                Row {
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: Tokens.space16

                    Rectangle {
                        width: 34
                        height: 34
                        radius: 17
                        color: Compositor.available ? MaterialTheme.primary : MaterialTheme.error
                        Rectangle {
                            anchors.centerIn: parent
                            width: 9
                            height: 9
                            radius: 4.5
                            color: MaterialTheme.surfaceContainerLowest
                        }
                    }

                    Column {
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 2
                        Row {
                            spacing: 12
                            Num { text: "COMPOSITOR"; font.pixelSize: 40 }
                            Lb {
                                anchors.baseline: parent.bottom
                                text: Compositor.backendName
                                color: MaterialTheme.primary
                                px: Tokens.font12
                            }
                        }
                        Lb { text: "phase 2 · live abstraction probe · no direct hyprctl in UI" }
                    }
                }

                Row {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: Tokens.space16

                    Column {
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 2
                        Lb { text: "backend"; horizontalAlignment: Text.AlignRight; width: parent.width }
                        Lb {
                            text: Compositor.available ? "ready" : "unavailable"
                            color: Compositor.available ? MaterialTheme.primary : MaterialTheme.error
                            horizontalAlignment: Text.AlignRight
                            width: parent.width
                        }
                    }

                    Column {
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 2
                        Lb { text: "lua / hyprland 0.57"; horizontalAlignment: Text.AlignRight; width: parent.width }
                        Lb {
                            text: Compositor.usingLua ? "lua dispatch" : "legacy dispatch"
                            color: MaterialTheme.surfaceInk
                            horizontalAlignment: Text.AlignRight
                            width: parent.width
                        }
                    }

                    SignalButton {
                        label: "close"
                        danger: true
                        onClicked: Qt.quit()
                    }
                }
            }

            Divider { Layout.fillWidth: true }

            // body
            RowLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: Tokens.space16

                // active + monitors
                ColumnLayout {
                    Layout.preferredWidth: 430
                    Layout.maximumWidth: 430
                    Layout.fillHeight: true
                    spacing: Tokens.space12

                    SectionTitle { text: "active focus" }

                    Surface {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 230
                        level: 2
                        radius: Tokens.radius18

                        Column {
                            anchors.fill: parent
                            anchors.margins: 20
                            spacing: 10

                            Row {
                                spacing: 12
                                Num {
                                    text: Compositor.activeWorkspace ? Compositor.activeWorkspace.id : "—"
                                    font.pixelSize: 58
                                }
                                Column {
                                    anchors.verticalCenter: parent.verticalCenter
                                    spacing: 2
                                    Lb { text: "workspace"; color: MaterialTheme.primary }
                                    Text {
                                        text: Compositor.activeWorkspace && Compositor.activeWorkspace.name.length
                                            ? Compositor.activeWorkspace.name
                                            : "unnamed"
                                        font.family: Tokens.fontUi
                                        font.pixelSize: Tokens.font20
                                        color: MaterialTheme.surfaceInk
                                    }
                                }
                            }

                            Divider { width: parent.width }

                            GridLayout {
                                width: parent.width
                                columns: 2
                                columnSpacing: 24
                                rowSpacing: 6

                                Lb { text: "monitor" }
                                Lb {
                                    text: Compositor.activeMonitor
                                        ? Compositor.activeMonitor.name + " · " + Compositor.activeMonitor.width + "×" + Compositor.activeMonitor.height
                                        : "none"
                                    color: MaterialTheme.surfaceInk
                                    horizontalAlignment: Text.AlignRight
                                }
                                Lb { text: "layout" }
                                Lb {
                                    text: Compositor.layout || "—"
                                    color: MaterialTheme.surfaceInk
                                    horizontalAlignment: Text.AlignRight
                                }
                                Lb { text: "fullscreen" }
                                Lb {
                                    text: Compositor.hasFullscreen ? "yes" : "no"
                                    color: Compositor.hasFullscreen ? MaterialTheme.error : MaterialTheme.surfaceInk
                                    horizontalAlignment: Text.AlignRight
                                }
                                Lb { text: "windows" }
                                Lb {
                                    text: Compositor.windows.length
                                    color: MaterialTheme.surfaceInk
                                    horizontalAlignment: Text.AlignRight
                                }
                            }

                            Divider { width: parent.width }

                            Text {
                                width: parent.width
                                text: Compositor.activeWindow
                                    ? Compositor.activeWindow.title || "untitled"
                                    : "no active window"
                                elide: Text.ElideRight
                                font.family: Tokens.fontUi
                                font.pixelSize: Tokens.font16
                                font.weight: Font.DemiBold
                                color: Compositor.activeWindow ? MaterialTheme.surfaceInk : MaterialTheme.surfaceVariantInk
                            }
                            Lb {
                                width: parent.width
                                text: Compositor.activeWindow
                                    ? (Compositor.activeWindow.appId || Compositor.activeWindow.class) + " · " + Compositor.activeWindow.address
                                    : "—"
                                elide: Text.ElideRight
                            }
                        }
                    }

                    SectionTitle {
                        Layout.topMargin: Tokens.space8
                        text: "monitors · " + Compositor.monitors.length
                    }

                    Repeater {
                        model: Compositor.monitors

                        Surface {
                            required property var modelData
                            Layout.fillWidth: true
                            Layout.preferredHeight: 64
                            level: modelData.focused ? 3 : 1
                            radius: Tokens.radius12

                            RowLayout {
                                anchors.fill: parent
                                anchors.margins: 12
                                spacing: 12

                                Rectangle {
                                    width: 8
                                    height: 8
                                    radius: 4
                                    color: modelData.focused ? MaterialTheme.primary : MaterialTheme.outline
                                }
                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 1
                                    Text {
                                        text: modelData.name
                                        font.family: Tokens.fontUi
                                        font.pixelSize: Tokens.font14
                                        font.weight: Font.DemiBold
                                        color: MaterialTheme.surfaceInk
                                    }
                                    Lb {
                                        text: modelData.description + " · " + modelData.width + "×" + modelData.height + " @" + modelData.scale
                                        elide: Text.ElideRight
                                        Layout.fillWidth: true
                                    }
                                }
                                Lb {
                                    text: modelData.activeWorkspace ? "ws " + modelData.activeWorkspace.id : "—"
                                    color: modelData.focused ? MaterialTheme.primary : MaterialTheme.surfaceVariantInk
                                }
                            }
                        }
                    }

                    Item { Layout.fillHeight: true }
                }

                // workspaces
                ColumnLayout {
                    Layout.preferredWidth: 420
                    Layout.maximumWidth: 420
                    Layout.fillHeight: true
                    spacing: Tokens.space8

                    SectionTitle { text: "workspaces · " + Compositor.workspaces.length }

                    Repeater {
                        model: Compositor.workspaces

                        Surface {
                            required property var modelData
                            Layout.fillWidth: true
                            Layout.preferredHeight: 58
                            level: modelData.focused ? 3 : (modelData.active ? 2 : 1)
                            radius: Tokens.radius12

                            RowLayout {
                                anchors.fill: parent
                                anchors.margins: 12
                                spacing: 10

                                Rectangle {
                                    width: 32
                                    height: 32
                                    radius: 16
                                    color: modelData.focused ? MaterialTheme.primary : MaterialTheme.surfaceContainerHighest
                                    Text {
                                        anchors.centerIn: parent
                                        text: modelData.id
                                        font.family: Tokens.fontMono
                                        font.pixelSize: 11
                                        color: modelData.focused ? MaterialTheme.primaryInk : MaterialTheme.surfaceInk
                                    }
                                }

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 1
                                    Text {
                                        text: modelData.name || ("workspace " + modelData.id)
                                        elide: Text.ElideRight
                                        Layout.fillWidth: true
                                        font.family: Tokens.fontUi
                                        font.pixelSize: Tokens.font14
                                        color: MaterialTheme.surfaceInk
                                    }
                                    Lb {
                                        text: modelData.monitor + " · " + modelData.layout + (modelData.hasFullscreen ? " · fullscreen" : "")
                                        elide: Text.ElideRight
                                        Layout.fillWidth: true
                                    }
                                }

                                Lb {
                                    text: modelData.windows.length + " win"
                                    color: modelData.focused ? MaterialTheme.primary : MaterialTheme.surfaceVariantInk
                                }
                            }
                        }
                    }

                    Item { Layout.fillHeight: true }
                }

                // windows
                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    spacing: Tokens.space8

                    SectionTitle { text: "windows · " + Compositor.windows.length }

                    Repeater {
                        model: Compositor.windows

                        Surface {
                            required property var modelData
                            Layout.fillWidth: true
                            Layout.preferredHeight: 58
                            level: modelData.focused ? 3 : 1
                            radius: Tokens.radius12

                            RowLayout {
                                anchors.fill: parent
                                anchors.margins: 12
                                spacing: 10

                                Rectangle {
                                    width: 4
                                    height: 28
                                    radius: 2
                                    color: modelData.focused ? MaterialTheme.primary : MaterialTheme.outlineVariant
                                }

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 1
                                    Text {
                                        text: modelData.title || modelData.appId || "untitled"
                                        elide: Text.ElideRight
                                        Layout.fillWidth: true
                                        font.family: Tokens.fontUi
                                        font.pixelSize: Tokens.font14
                                        font.weight: modelData.focused ? Font.DemiBold : Font.Normal
                                        color: MaterialTheme.surfaceInk
                                    }
                                    Lb {
                                        text: (modelData.class || modelData.appId) + " · ws " + modelData.workspace
                                            + (modelData.floating ? " · float" : "")
                                            + (modelData.fullscreen ? " · full" : "")
                                        elide: Text.ElideRight
                                        Layout.fillWidth: true
                                    }
                                }

                                Lb {
                                    text: modelData.width + "×" + modelData.height
                                    color: MaterialTheme.surfaceVariantInk
                                }
                            }
                        }
                    }

                    Item { Layout.fillHeight: true }
                }
            }

            Divider { Layout.fillWidth: true }

            // capabilities + actions
            RowLayout {
                Layout.fillWidth: true
                Layout.preferredHeight: 44
                spacing: Tokens.space8

                Capability { label: "monitors"; on: Compositor.capabilities.monitors === true }
                Capability { label: "workspaces"; on: Compositor.capabilities.workspaces === true }
                Capability { label: "windows"; on: Compositor.capabilities.windows === true }
                Capability { label: "focus"; on: Compositor.capabilities.focus === true }
                Capability { label: "floating"; on: Compositor.capabilities.floating === true }
                Capability { label: "fullscreen"; on: Compositor.capabilities.fullscreen === true }
                Capability { label: "close"; on: Compositor.capabilities.close === true }
                Capability { label: "lua"; on: Compositor.capabilities.lua === true }

                Item { Layout.fillWidth: true }

                SignalButton {
                    label: "focus current ws"
                    active: Compositor.activeWorkspace !== null
                    onClicked: Compositor.focusWorkspace(Compositor.activeWorkspace.id)
                }
                SignalButton {
                    label: "refresh"
                    onClicked: Compositor.refresh()
                }
            }
        }
    }

    component SectionTitle: Item {
        id: title
        property string text
        implicitHeight: 28
        Layout.fillWidth: true

        Lb {
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            text: title.text
            color: MaterialTheme.surfaceVariantInk
            px: Tokens.font11
        }

        Divider {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
        }
    }

    component Capability: Rectangle {
        id: cap
        property string label
        property bool on: false

        implicitWidth: capLabel.implicitWidth + 18
        implicitHeight: 28
        radius: 14
        color: cap.on ? MaterialTheme.secondaryContainer : MaterialTheme.surfaceContainerHigh
        border.width: 1
        border.color: cap.on ? MaterialTheme.secondary : MaterialTheme.outlineVariant

        Lb {
            id: capLabel
            anchors.centerIn: parent
            text: cap.label
            color: cap.on ? MaterialTheme.secondaryContainerInk : MaterialTheme.surfaceVariantInk
            px: 10
        }
    }
}
