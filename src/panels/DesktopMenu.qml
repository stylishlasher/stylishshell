import QtQuick
import Quickshell
import Quickshell.Wayland
import "../theme"
import "../components"
import "../services"

// Мини-меню по правому клику на пустом рабочем столе.
PanelWindow {
    id: root
    required property var screenData
    property var layout: null

    readonly property real s: root.layout ? root.layout.scale : 1
    function px(v) { return Math.round(v * root.s); }

    screen: root.screenData
    anchors { top: true; left: true }
    margins.left: Math.max(root.px(8), Math.min(ShellState.desktopMenuX, (root.screenData ? root.screenData.width : 1920) - root.implicitWidth - root.px(8)))
    margins.top: Math.max(root.px(8), Math.min(ShellState.desktopMenuY, (root.screenData ? root.screenData.height : 1200) - root.implicitHeight - root.px(8)))
    implicitWidth: root.px(280)
    implicitHeight: content.implicitHeight + root.px(16)
    color: "transparent"
    visible: ShellState.desktopMenuOpen
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "stylishshell-desktop-menu"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    Rectangle {
        anchors.fill: parent
        radius: Tokens.radius12
        color: MaterialTheme.surfaceContainer
        border.width: 1
        border.color: MaterialTheme.outlineVariant

        Column {
            id: content
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: root.px(8)
            spacing: root.px(2)

            Lb { text: "desktop"; color: MaterialTheme.primary; px: root.px(9); leftPadding: root.px(8); topPadding: root.px(4); bottomPadding: root.px(4) }

            MenuRow { glyph: "search"; label: "Launcher"; onClicked: { ShellState.setLauncher(true); ShellState.closeDesktopMenu(); } }
            MenuRow { glyph: "wallpaper"; label: "Random wallpaper"; onClicked: { Wallpaper.random(); ShellState.closeDesktopMenu(); } }
            MenuRow { glyph: "imagesmode"; label: "Wallpapers…"; onClicked: { ShellState.setWallpaperOpen(true); ShellState.closeDesktopMenu(); } }
            MenuRow { glyph: "widgets"; label: "Edit widgets"; onClicked: { ShellState.widgetsEditing = true; ShellState.closeDesktopMenu(); } }
            MenuRow { glyph: "add_box"; label: "Add widget"; onClicked: { ShellState.setWidgetPicker(true); ShellState.closeDesktopMenu(); } }
            MenuRow { glyph: "dark_mode"; label: NightLight.enabled ? "Night light · on" : "Night light"; onClicked: { NightLight.toggle(); ShellState.closeDesktopMenu(); } }
            MenuRow { glyph: "celebration"; label: Festive.enabled ? "New Year · on" : "New Year"; onClicked: { Festive.toggle(); ShellState.closeDesktopMenu(); } }
            MenuRow { glyph: "sports_esports"; label: "Game overlay"; onClicked: { ShellState.gameOpen = true; ShellState.closeDesktopMenu(); } }
            MenuRow { glyph: "settings"; label: "Settings"; onClicked: { ShellState.openSettings(); ShellState.closeDesktopMenu(); } }
            MenuRow { glyph: "close"; label: "Close"; onClicked: ShellState.closeDesktopMenu() }
        }
    }

    component MenuRow: Rectangle {
        id: row
        property string glyph
        property string label
        signal clicked()

        width: parent ? parent.width : 0
        height: root.px(34)
        radius: Tokens.radius6
        color: rowHover.hovered ? MaterialTheme.surfaceContainerHigh : "transparent"
        Behavior on color { ColorAnimation { duration: Motion.duration(Motion.fast) } }

        Row {
            anchors.fill: parent
            anchors.leftMargin: root.px(8)
            anchors.rightMargin: root.px(8)
            spacing: root.px(9)
            Symbol { anchors.verticalCenter: parent.verticalCenter; text: row.glyph; px: root.px(15); color: MaterialTheme.surfaceVariantInk }
            Lb { anchors.verticalCenter: parent.verticalCenter; text: row.label; color: MaterialTheme.surfaceInk; px: root.px(10) }
        }

        HoverHandler { id: rowHover; cursorShape: Qt.PointingHandCursor }
        TapHandler { onTapped: row.clicked() }
    }
}
