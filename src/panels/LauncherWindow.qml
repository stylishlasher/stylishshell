import QtQuick
import Quickshell
import Quickshell.Wayland
import "../theme"
import "../components"
import "../services"

// Лаунчер SIGNAL: floating surface по центру сверху, поиск приложений,
// frecency и команды через `>`. Клавиатура: ↑↓ / Enter / Esc.
PanelWindow {
    id: root

    required property var screenData
    property var layout: null

    readonly property real s: root.layout ? root.layout.scale : 1
    readonly property int screenW: root.layout ? root.layout.screenWidth : 1920
    readonly property int screenH: root.layout ? root.layout.screenHeight : 1200
    readonly property int f: root.layout ? root.layout.f : 0
    readonly property int barH: root.layout ? root.layout.barHeight : 40
    readonly property int innerW: root.layout ? root.layout.innerWidth : root.screenW
    readonly property int leftInset: (ShellState.sidebarOpen && ShellState.sidebarSide !== "right" && root.layout) ? root.layout.sidebarWidth : 0
    readonly property int rightInset: (ShellState.sidebarOpen && ShellState.sidebarSide === "right" && root.layout) ? root.layout.sidebarWidth : 0
    readonly property int rowH: root.px(46)
    readonly property int visibleRows: 7
    readonly property bool open: ShellState.launcherOpen

    property real progress: root.open ? 1 : 0
    Behavior on progress {
        NumberAnimation {
            duration: Motion.duration(Motion.normal)
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Motion.emphasizedDecelerate
        }
    }

    function px(value) { return Math.round(value * root.s); }

    screen: root.screenData
    anchors { top: true; left: true }
    margins.top: root.f + root.barH
    margins.left: Math.round(root.f + root.leftInset + Math.max(0, (root.innerW - root.leftInset - root.rightInset - root.implicitWidth) / 2))
    implicitWidth: root.px(Tokens.launcherWidth)
    implicitHeight: root.px(58) + root.px(40) + 1 + (root.visibleRows * root.rowH + root.px(10)) + 1 + root.px(38)
    color: "transparent"
    visible: root.open || root.progress > 0.001
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "stylishshell-launcher"
    focusable: root.open
    WlrLayershell.keyboardFocus: root.open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    Connections {
        target: ShellState
        function onLauncherOpenChanged() {
            if (!ShellState.launcherOpen) {
                Launcher.setMode("apps");
                return;
            }
            Launcher.clear();
            search.text = "";
            search.forceActiveFocus();
            Qt.callLater(search.forceActiveFocus);
        }
    }

    Connections {
        target: Launcher
        function onModeChanged() {
            if (search.text !== "") search.text = "";
            Launcher.selected = 0;
            search.forceActiveFocus();
        }
        function onSelectedChanged() {
            if (Launcher.selected >= 0) list.positionViewAtIndex(Launcher.selected, ListView.Contain);
        }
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

            // ---- search ----
            Item {
                width: parent.width
                height: root.px(58)

                Symbol {
                    id: searchIcon
                    anchors.left: parent.left
                    anchors.leftMargin: root.px(18)
                    anchors.verticalCenter: parent.verticalCenter
                    text: Launcher.mode === "emoji" ? "mood"
                        : Launcher.mode === "clipboard" ? "content_paste"
                        : Launcher.commandMode ? "terminal" : "search"
                    px: root.px(19)
                    color: Launcher.commandMode ? MaterialTheme.tertiary : MaterialTheme.primary
                }

                TextInput {
                    id: search
                    anchors.left: searchIcon.right
                    anchors.right: escChip.left
                    anchors.leftMargin: root.px(12)
                    anchors.rightMargin: root.px(10)
                    anchors.verticalCenter: parent.verticalCenter
                    text: Launcher.query
                    selectByMouse: true
                    activeFocusOnPress: true
                    font.family: Tokens.fontUi
                    font.pixelSize: root.px(15)
                    color: MaterialTheme.surfaceInk
                    selectionColor: MaterialTheme.primary
                    selectedTextColor: MaterialTheme.surface
                    onTextChanged: {
                        if (text !== Launcher.query) Launcher.query = text;
                        Launcher.setSelected(0);
                    }
                    onAccepted: Launcher.activate()

                    Connections {
                        target: Launcher
                        function onQueryChanged() {
                            if (Launcher.query === "" && search.text !== "") search.text = "";
                        }
                    }

                    Keys.onPressed: (event) => {
                        if (event.key === Qt.Key_Up) {
                            Launcher.move(-1);
                            event.accepted = true;
                        } else if (event.key === Qt.Key_Down) {
                            Launcher.move(1);
                            event.accepted = true;
                        } else if (event.key === Qt.Key_PageUp) {
                            Launcher.move(-5);
                            event.accepted = true;
                        } else if (event.key === Qt.Key_PageDown) {
                            Launcher.move(5);
                            event.accepted = true;
                        } else if (event.key === Qt.Key_Escape) {
                            Launcher.close();
                            event.accepted = true;
                        }
                    }
                }

                Text {
                    anchors.left: searchIcon.right
                    anchors.leftMargin: root.px(12)
                    anchors.verticalCenter: parent.verticalCenter
                    visible: search.text.length === 0
                    text: Launcher.mode === "emoji" ? "Search emoji · fire, heart, cat…"
                        : Launcher.mode === "clipboard" ? "Search clipboard history"
                        : "Search apps or type > for commands"
                    font.family: Tokens.fontUi
                    font.pixelSize: root.px(15)
                    color: MaterialTheme.surfaceVariantInk
                }

                Rectangle {
                    id: escChip
                    anchors.right: parent.right
                    anchors.rightMargin: root.px(14)
                    anchors.verticalCenter: parent.verticalCenter
                    width: escLabel.implicitWidth + root.px(14)
                    height: root.px(24)
                    radius: height / 2
                    color: MaterialTheme.surfaceContainerHighest
                    border.width: 1
                    border.color: MaterialTheme.outlineVariant

                    Lb { id: escLabel; anchors.centerIn: parent; text: "esc"; px: root.px(8); color: MaterialTheme.surfaceVariantInk }
                    HoverHandler { cursorShape: Qt.PointingHandCursor }
                    TapHandler { onTapped: Launcher.close() }
                }
            }

            // ---- modes ----
            Item {
                width: parent.width
                height: root.px(40)

                Row {
                    anchors.left: parent.left
                    anchors.leftMargin: root.px(14)
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: root.px(6)

                    Repeater {
                        model: [
                            { id: "apps", label: "apps", glyph: "apps" },
                            { id: "emoji", label: "emoji", glyph: "mood" },
                            { id: "clipboard", label: "clipboard", glyph: "content_paste" }
                        ]

                        Rectangle {
                            required property var modelData
                            width: modeRow.implicitWidth + root.px(20)
                            height: root.px(28)
                            radius: height / 2
                            color: Launcher.mode === modelData.id ? MaterialTheme.primaryContainer
                                : modeHover.hovered ? MaterialTheme.surfaceContainerHighest : MaterialTheme.surfaceContainerHigh
                            border.width: 1
                            border.color: Launcher.mode === modelData.id ? MaterialTheme.primary : MaterialTheme.outlineVariant
                            Behavior on color { ColorAnimation { duration: Motion.duration(Motion.fast) } }

                            Row {
                                id: modeRow
                                anchors.centerIn: parent
                                spacing: root.px(5)
                                Symbol { anchors.verticalCenter: parent.verticalCenter; text: modelData.glyph; px: root.px(14); color: Launcher.mode === modelData.id ? MaterialTheme.primaryContainerInk : MaterialTheme.surfaceVariantInk }
                                Lb { anchors.verticalCenter: parent.verticalCenter; text: modelData.label; px: root.px(8); color: Launcher.mode === modelData.id ? MaterialTheme.primaryContainerInk : MaterialTheme.surfaceVariantInk }
                            }
                            HoverHandler { id: modeHover; cursorShape: Qt.PointingHandCursor }
                            TapHandler { onTapped: { Launcher.setMode(modelData.id); search.forceActiveFocus(); } }
                        }
                    }
                }
            }

            Rectangle { width: parent.width; height: 1; color: MaterialTheme.outlineVariant }

            // ---- results ----
            Item {
                width: parent.width
                height: root.visibleRows * root.rowH + root.px(10)

                ListView {
                    id: list
                    anchors.fill: parent
                    anchors.topMargin: root.px(5)
                    anchors.bottomMargin: root.px(5)
                    anchors.leftMargin: root.px(8)
                    anchors.rightMargin: root.px(8)
                    clip: true
                    spacing: root.px(2)
                    model: Launcher.results
                    boundsBehavior: Flickable.StopAtBounds

                    delegate: Rectangle {
                        id: row
                        required property int index
                        required property var modelData

                        width: list.width
                        height: root.rowH
                        radius: Tokens.radius12
                        color: index === Launcher.selected
                            ? MaterialTheme.primaryContainer
                            : rowHover.hovered ? MaterialTheme.surfaceContainerHighest : "transparent"
                        Behavior on color { ColorAnimation { duration: Motion.duration(Motion.fast) } }

                        readonly property bool active: index === Launcher.selected
                        readonly property color ink: row.active ? MaterialTheme.primaryContainerInk : MaterialTheme.surfaceInk
                        readonly property color dim: row.active
                            ? MaterialTheme.alpha(MaterialTheme.primaryContainerInk, 0.7)
                            : MaterialTheme.surfaceVariantInk

                        Text {
                            visible: row.modelData.kind === "emoji"
                            anchors.left: parent.left
                            anchors.leftMargin: root.px(10)
                            anchors.verticalCenter: parent.verticalCenter
                            width: root.px(32)
                            text: row.modelData.glyph || ""
                            font.pixelSize: root.px(22)
                            horizontalAlignment: Text.AlignHCenter
                        }

                        Image {
                            id: appIcon
                            visible: row.modelData.kind === "app"
                            anchors.left: parent.left
                            anchors.leftMargin: root.px(12)
                            anchors.verticalCenter: parent.verticalCenter
                            width: root.px(26)
                            height: width
                            sourceSize.width: root.px(26) * 2
                            sourceSize.height: root.px(26) * 2
                            fillMode: Image.PreserveAspectFit
                            asynchronous: true
                            source: {
                                if (row.modelData.kind !== "app") return "";
                                const icon = (row.modelData.entry && row.modelData.entry.icon) || "";
                                if (icon.startsWith("/")) return "file://" + icon;
                                return Quickshell.iconPath(icon, "application-x-executable");
                            }
                        }

                        Symbol {
                            visible: row.modelData.kind === "action" || row.modelData.kind === "command" || row.modelData.kind === "clip"
                            anchors.left: parent.left
                            anchors.leftMargin: root.px(15)
                            anchors.verticalCenter: parent.verticalCenter
                            text: row.modelData.kind === "clip" ? (row.modelData.hint === "image" ? "image" : "content_paste") : (row.modelData.glyph || "apps")
                            px: root.px(19)
                            color: row.active ? MaterialTheme.primaryContainerInk : MaterialTheme.primary
                        }

                        Column {
                            anchors.left: parent.left
                            anchors.leftMargin: root.px(50)
                            anchors.right: badge.left
                            anchors.rightMargin: root.px(10)
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: root.px(1)

                            Text {
                                width: parent.width
                                text: row.modelData.name || ""
                                elide: Text.ElideRight
                                font.family: Tokens.fontUi
                                font.pixelSize: root.px(13)
                                font.weight: Font.Medium
                                color: row.ink
                            }
                            Text {
                                width: parent.width
                                visible: text.length > 0
                                text: row.modelData.hint || ""
                                elide: Text.ElideRight
                                font.family: Tokens.fontUi
                                font.pixelSize: root.px(10)
                                color: row.dim
                            }
                        }

                        Lb {
                            id: badge
                            anchors.right: parent.right
                            anchors.rightMargin: root.px(12)
                            anchors.verticalCenter: parent.verticalCenter
                            text: row.active ? (row.modelData.kind === "app" ? "enter" : "copy")
                                : (row.modelData.kind === "command" ? "bash"
                                : row.modelData.kind === "action" ? "action"
                                : row.modelData.kind === "emoji" ? "emoji"
                                : row.modelData.kind === "clip" ? "clip" : "")
                            px: root.px(8)
                            color: row.dim
                        }

                        HoverHandler { id: rowHover; cursorShape: Qt.PointingHandCursor }
                        TapHandler { onTapped: Launcher.activate(row.modelData) }
                    }
                }

                Column {
                    anchors.centerIn: parent
                    spacing: root.px(4)
                    visible: Launcher.results.length === 0

                    Symbol { anchors.horizontalCenter: parent.horizontalCenter; text: "search_off"; px: root.px(22); color: MaterialTheme.surfaceVariantInk }
                    Lb { anchors.horizontalCenter: parent.horizontalCenter; text: "nothing found"; px: root.px(9) }
                }
            }

            Rectangle { width: parent.width; height: 1; color: MaterialTheme.outlineVariant }

            // ---- footer ----
            Item {
                width: parent.width
                height: root.px(38)

                Row {
                    anchors.left: parent.left
                    anchors.leftMargin: root.px(16)
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: root.px(6)

                    Lb { anchors.verticalCenter: parent.verticalCenter; text: "↑↓"; px: root.px(8); color: MaterialTheme.surfaceInk }
                    Lb { anchors.verticalCenter: parent.verticalCenter; text: "navigate"; px: root.px(8) }
                    Lb { anchors.verticalCenter: parent.verticalCenter; text: "·"; px: root.px(8) }
                    Lb { anchors.verticalCenter: parent.verticalCenter; text: "↵"; px: root.px(8); color: MaterialTheme.surfaceInk }
                    Lb { anchors.verticalCenter: parent.verticalCenter; text: "open"; px: root.px(8) }
                }

                Lb {
                    anchors.right: parent.right
                    anchors.rightMargin: root.px(16)
                    anchors.verticalCenter: parent.verticalCenter
                    text: Launcher.results.length + " · " + (Launcher.mode === "emoji" ? "emoji" : Launcher.mode === "clipboard" ? "clips" : "apps")
                    px: root.px(8)
                }
            }
        }
    }

    Component.onCompleted: Qt.callLater(search.forceActiveFocus)
}
