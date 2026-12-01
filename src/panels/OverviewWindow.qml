import QtQuick
import Quickshell
import Quickshell.Wayland
import "../theme"
import "../components"
import "../services"
import "../compositor"

// Overview на «0»: адаптивная сетка живых превью окон всех воркспейсов.
PanelWindow {
    id: root

    required property var screenData
    property var layout: null

    readonly property real s: root.layout ? root.layout.scale : 1
    readonly property bool open: ShellState.overviewOpen
    readonly property int gap: Math.round(12 * root.s)
    readonly property int pad: Math.round(44 * root.s)

    property real progress: root.open ? 1 : 0
    Behavior on progress {
        NumberAnimation {
            duration: Motion.duration(Motion.fast)
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Motion.emphasizedDecelerate
        }
    }

    function px(value) { return Math.round(value * root.s); }

    function activate(index) {
        const w = Compositor.windows[index];
        if (!w) return;
        Compositor.focusWindow(w.address);
        ShellState.setOverview(false);
    }

    screen: root.screenData
    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    visible: root.open || root.progress > 0.001
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "stylishshell-overview"
    focusable: root.open
    WlrLayershell.keyboardFocus: root.open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    property int current: 0

    Connections {
        target: ShellState
        function onOverviewOpenChanged() {
            if (ShellState.overviewOpen) {
                root.current = 0;
                Qt.callLater(focusScope.forceActiveFocus);
            }
        }
    }

    FocusScope {
        id: focusScope
        anchors.fill: parent
        focus: true
        opacity: root.progress

        Keys.onEscapePressed: ShellState.setOverview(false)
        Keys.onReturnPressed: root.activate(root.current)
        Keys.onEnterPressed: root.activate(root.current)
        Keys.onLeftPressed: root.current = Math.max(0, root.current - 1)
        Keys.onRightPressed: root.current = Math.min(Compositor.windows.length - 1, root.current + 1)
        Keys.onUpPressed: root.current = Math.max(0, root.current - grid.cols)
        Keys.onDownPressed: root.current = Math.min(Compositor.windows.length - 1, root.current + grid.cols)

        Rectangle {
            anchors.fill: parent
            color: MaterialTheme.surfaceContainerLow
        }

        Column {
            anchors.fill: parent
            anchors.margins: root.pad
            spacing: root.px(16)

            // header
            Row {
                width: parent.width
                spacing: root.px(12)

                Column {
                    width: parent.width - wsLabel.width - hintLabel.width - root.px(40)
                    spacing: root.px(2)
                    Text {
                        text: "overview"
                        font.family: Tokens.fontUi
                        font.pixelSize: root.px(26)
                        font.weight: Font.DemiBold
                        color: MaterialTheme.surfaceInk
                    }
                    Lb {
                        text: Compositor.windows.length + " windows · " + grid.cols + " columns"
                        px: root.px(9)
                        color: MaterialTheme.surfaceVariantInk
                    }
                }

                Lb {
                    id: wsLabel
                    anchors.verticalCenter: parent.verticalCenter
                    text: "ws " + (Compositor.activeWorkspace ? Compositor.activeWorkspace.id : "—")
                    px: root.px(9)
                    color: MaterialTheme.primary
                }
                Lb { id: hintLabel; anchors.verticalCenter: parent.verticalCenter; text: "esc closes"; px: root.px(9) }
            }

            // workspaces
            Row {
                spacing: root.px(6)
                Repeater {
                    model: 9

                    Rectangle {
                        required property int index
                        readonly property int wsId: index + 1
                        readonly property var ws: {
                            const list = Compositor.workspaces;
                            for (let i = 0; i < list.length; i++) if (Number(list[i].id) === wsId) return list[i];
                            return null;
                        }
                        readonly property bool active: Compositor.activeWorkspace ? Number(Compositor.activeWorkspace.id) === wsId : false
                        readonly property bool occupied: ws && ws.windows ? ws.windows.length > 0 : false

                        width: root.px(44)
                        height: root.px(30)
                        radius: Tokens.radius6
                        color: active ? MaterialTheme.primaryContainer
                            : wsHover.hovered ? MaterialTheme.surfaceContainerHighest : MaterialTheme.surfaceContainer
                        border.width: 1
                        border.color: active ? MaterialTheme.primary : MaterialTheme.outlineVariant

                        Text {
                            anchors.centerIn: parent
                            text: parent.wsId
                            font.family: Tokens.fontDisplay
                            font.pixelSize: root.px(15)
                            color: parent.active ? MaterialTheme.primaryContainerInk
                                : parent.occupied ? MaterialTheme.surfaceInk : MaterialTheme.surfaceVariantInk
                        }

                        HoverHandler { id: wsHover; cursorShape: Qt.PointingHandCursor }
                        TapHandler {
                            onTapped: {
                                Compositor.focusWorkspace(parent.wsId);
                                ShellState.setOverview(false);
                            }
                        }
                    }
                }
            }

            // windows: adaptive live preview grid
            Item {
                width: parent.width
                height: parent.height - root.px(118)
                clip: true

                GridView {
                    id: grid
                    anchors.fill: parent
                    clip: true
                    readonly property int cols: Math.max(2, Math.min(5, Math.min(Math.max(1, Compositor.windows.length), Math.floor(width / root.px(330)))))
                    cellWidth: Math.floor((width + root.gap) / cols)
                    cellHeight: Math.round((cellWidth - root.gap) * 9 / 16) + root.px(54) + root.gap
                    boundsBehavior: Flickable.StopAtBounds
                    model: Compositor.windows
                    currentIndex: root.current
                    onCurrentIndexChanged: positionViewAtIndex(currentIndex, GridView.Contain)

                    delegate: Item {
                        id: cell
                        required property int index
                        required property var modelData
                        readonly property bool active: Compositor.activeWindow
                            && Compositor.activeWindow.address === modelData.address
                        readonly property var entry: modelData
                            ? DesktopEntries.heuristicLookup(modelData.class || modelData.appId || "")
                            : null

                        width: grid.cellWidth
                        height: grid.cellHeight

                        Rectangle {
                            id: card
                            anchors.fill: parent
                            anchors.margins: root.gap / 2
                            radius: Tokens.radius18
                            color: cell.index === root.current
                                ? MaterialTheme.surfaceContainerHigh : MaterialTheme.surfaceContainer
                            border.width: cell.active ? 2 : 1
                            border.color: cell.active
                                ? MaterialTheme.primary
                                : cell.index === root.current ? MaterialTheme.outline : MaterialTheme.outlineVariant
                            clip: true

                            // live preview
                            Rectangle {
                                id: preview
                                anchors.left: parent.left
                                anchors.right: parent.right
                                anchors.top: parent.top
                                height: Math.round(width * 9 / 16)
                                color: MaterialTheme.surfaceContainerHighest
                                clip: true

                                ScreencopyView {
                                    id: shot
                                    readonly property real shotAspect: sourceSize.height > 0
                                        ? sourceSize.width / sourceSize.height : 16 / 9
                                    anchors.centerIn: parent
                                    width: hasContent ? Math.max(preview.width, preview.height * shotAspect) : preview.width
                                    height: hasContent ? Math.max(preview.height, preview.width / shotAspect) : preview.height
                                    captureSource: root.open ? Compositor.toplevelFor(cell.modelData.address) : null
                                    live: true
                                    visible: hasContent
                                }

                                // scrim for the badge
                                Rectangle {
                                    anchors.fill: parent
                                    gradient: Gradient {
                                        GradientStop { position: 0.0; color: MaterialTheme.alpha(MaterialTheme.surface, 0.55) }
                                        GradientStop { position: 0.35; color: "transparent" }
                                        GradientStop { position: 1.0; color: "transparent" }
                                    }
                                }

                                Row {
                                    anchors.left: parent.left
                                    anchors.top: parent.top
                                    anchors.margins: root.px(10)
                                    spacing: root.px(7)

                                    Rectangle {
                                        width: root.px(26); height: width; radius: Tokens.radius6
                                        color: MaterialTheme.alpha(MaterialTheme.surfaceContainer, 0.9)
                                        Image {
                                            anchors.fill: parent
                                            anchors.margins: root.px(4)
                                            source: cell.entry ? Quickshell.iconPath(cell.entry.icon, "application-x-executable") : "application-x-executable"
                                            sourceSize.width: root.px(18) * 2
                                            sourceSize.height: root.px(18) * 2
                                            fillMode: Image.PreserveAspectFit
                                            asynchronous: true
                                        }
                                    }
                                    Rectangle {
                                        width: wsChip.implicitWidth + root.px(14); height: root.px(26); radius: Tokens.radius6
                                        color: MaterialTheme.alpha(MaterialTheme.surfaceContainer, 0.9)
                                        Lb {
                                            id: wsChip
                                            anchors.centerIn: parent
                                            text: "ws " + (cell.modelData ? cell.modelData.workspace : "?")
                                            px: root.px(8)
                                            color: cell.active ? MaterialTheme.primary : MaterialTheme.surfaceInk
                                        }
                                    }
                                }
                            }

                            Column {
                                anchors.left: parent.left
                                anchors.right: parent.right
                                anchors.top: preview.bottom
                                anchors.leftMargin: root.px(12)
                                anchors.rightMargin: root.px(12)
                                anchors.topMargin: root.px(7)
                                spacing: root.px(1)

                                Text {
                                    width: parent.width
                                    text: cell.modelData ? (cell.modelData.title || "untitled") : ""
                                    elide: Text.ElideRight
                                    font.family: Tokens.fontUi
                                    font.pixelSize: root.px(12)
                                    font.weight: Font.Medium
                                    color: MaterialTheme.surfaceInk
                                }
                                Lb {
                                    width: parent.width
                                    text: cell.modelData ? (cell.modelData.class || cell.modelData.appId || "window") : ""
                                    elide: Text.ElideRight
                                    px: root.px(8)
                                    color: cell.active ? MaterialTheme.primary : MaterialTheme.surfaceVariantInk
                                }
                            }

                            HoverHandler { id: cardHover; cursorShape: Qt.PointingHandCursor }
                            TapHandler {
                                onTapped: {
                                    root.current = cell.index;
                                    root.activate(cell.index);
                                }
                            }
                        }
                    }
                }

                Column {
                    anchors.centerIn: parent
                    spacing: root.px(6)
                    visible: Compositor.windows.length === 0
                    Symbol { anchors.horizontalCenter: parent.horizontalCenter; text: "select_window"; px: root.px(26); color: MaterialTheme.surfaceVariantInk }
                    Lb { anchors.horizontalCenter: parent.horizontalCenter; text: "no windows"; px: root.px(9) }
                }
            }
        }
    }
}
