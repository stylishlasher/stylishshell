import QtQuick
import "../services"
import Quickshell
import Quickshell.Wayland
import "../components"
import "../theme"
import "."

PanelWindow {
    id: root
    required property var screenData
    property var layout: null

    readonly property real s: root.layout ? root.layout.scale : 1
    readonly property bool pinned: GameStore.isPinned("crosshair")
    readonly property real frameSize: Math.round(GameStore.crosshairSize * root.s + 22)
    readonly property real ox: GameStore.crosshairOffsetX * root.s
    readonly property real oy: GameStore.crosshairOffsetY * root.s
    readonly property real groupX: Math.round((root.width - root.frameSize) / 2 + root.ox)
    readonly property real groupY: Math.round((root.height - root.frameSize) / 2 + root.oy)
    readonly property bool headerVisible: !root.pinned || ShellState.gameOpen

    property real pressGX: 0
    property real pressGY: 0
    property real startOffX: 0
    property real startOffY: 0
    property bool dragging: false

    screen: root.screenData
    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "stylishshell-crosshair"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    // Кликабельна только шапка, пока прицел не закреплён. Закреплённый
    // прицел полностью click-through, чтобы не мешать игре.
    mask: Region {
        x: root.headerVisible ? Math.round(crosshairHeader.x) : 0
        y: root.headerVisible ? Math.round(crosshairHeader.y) : 0
        width: root.headerVisible ? crosshairHeader.width : 0
        height: root.headerVisible ? crosshairHeader.height : 0
    }
    visible: (ShellState.gameOpen && GameStore.isOpen("crosshair")) || root.pinned

    // Прицел
    Item {
        id: crosshairGroup
        x: root.groupX
        y: root.groupY
        width: root.frameSize
        height: root.frameSize
        opacity: 1

        Rectangle {
            anchors.fill: parent
            color: "transparent"
            radius: Tokens.radius6
            border.width: 1
            border.color: MaterialTheme.alpha(MaterialTheme.outlineVariant, 0.55)
        }

        Crosshair {
            anchors.centerIn: parent
            style: GameStore.crosshairStyle
            color: GameStore.crosshairColor
            size: Math.round(GameStore.crosshairSize * root.s)
            thickness: Math.round(GameStore.crosshairThickness * root.s)
            gap: Math.round(GameStore.crosshairGap * root.s)
            dot: GameStore.crosshairDot
            opacity: 1
        }
    }

    // Шапка: заголовок + крест (закрыть), булавка (pinned), центрирование.
    Rectangle {
        id: crosshairHeader
        visible: root.headerVisible
        x: Math.round((root.width - width) / 2 + root.ox)
        y: Math.round(root.groupY - height - Math.round(8 * root.s))
        width: Math.round(220 * root.s)
        height: Math.round(34 * root.s)
        radius: Tokens.radius6
        color: MaterialTheme.surfaceContainerHigh
        border.width: 1
        border.color: MaterialTheme.outlineVariant

        Row {
            id: crosshairTitle
            anchors.left: parent.left
            anchors.right: crosshairButtons.left
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            anchors.leftMargin: Math.round(8 * root.s)
            anchors.rightMargin: Math.round(4 * root.s)
            spacing: Math.round(6 * root.s)

            Symbol { anchors.verticalCenter: parent.verticalCenter; text: "point_scan"; px: Math.round(15 * root.s); color: MaterialTheme.primary }
            Lb { anchors.verticalCenter: parent.verticalCenter; text: "crosshair"; color: MaterialTheme.primary; px: Math.round(9 * root.s); elide: Text.ElideRight }
        }

        Row {
            id: crosshairButtons
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            anchors.rightMargin: Math.round(4 * root.s)
            spacing: Math.round(4 * root.s)

            Rectangle {
                width: Math.round(26 * root.s); height: width; radius: width / 2
                color: root.pinned ? MaterialTheme.secondaryContainer : "transparent"
                Symbol { anchors.centerIn: parent; text: "push_pin"; px: Math.round(13 * root.s); filled: root.pinned; color: MaterialTheme.primary }
                HoverHandler { cursorShape: Qt.PointingHandCursor }
                TapHandler { onTapped: GameStore.togglePin("crosshair") }
            }
            Rectangle {
                width: Math.round(26 * root.s); height: width; radius: width / 2
                color: "transparent"
                Symbol { anchors.centerIn: parent; text: "recenter"; px: Math.round(14 * root.s); color: MaterialTheme.primary }
                HoverHandler { cursorShape: Qt.PointingHandCursor }
                TapHandler { onTapped: GameStore.setCrosshair({ offsetX: 0, offsetY: 0 }) }
            }
        }

        MouseArea {
            anchors.fill: parent
            anchors.rightMargin: crosshairButtons.width + Math.round(10 * root.s)
            cursorShape: Qt.OpenHandCursor
            onPressed: (mouse) => {
                const p = mapToItem(null, mouse.x, mouse.y);
                root.pressGX = p.x;
                root.pressGY = p.y;
                root.startOffX = GameStore.crosshairOffsetX;
                root.startOffY = GameStore.crosshairOffsetY;
                root.dragging = true;
            }
            onPositionChanged: (mouse) => {
                if (!root.dragging) return;
                const p = mapToItem(null, mouse.x, mouse.y);
                GameStore.setCrosshair({
                    offsetX: root.startOffX + (p.x - root.pressGX) / root.s,
                    offsetY: root.startOffY + (p.y - root.pressGY) / root.s
                });
            }
            onReleased: root.dragging = false
            onCanceled: root.dragging = false
        }
    }
}
