import QtQuick
import Quickshell
import Quickshell.Wayland
import Qt5Compat.GraphicalEffects
import "../theme"
import "../components"
import "../services"
import "../widgets"
import "."

// Одно окно виджета = fullscreen-слой + карточка внутри.
// Окно не двигается во время drag, поэтому mapToItem(null, mouse.x, mouse.y)
// даёт глобальные координаты экрана, и drag/resize не «заедает».
PanelWindow {
    id: root
    required property var screenData
    required property string widgetId
    property var layout: null

    readonly property real s: root.layout ? root.layout.scale : 1
    readonly property var stored: GameStore.layouts[root.widgetId] || ({})
    readonly property var baseSize: GameStore.sizes[root.widgetId] || { w: 320, h: 220 }
    readonly property var minSize: GameStore.minSizes[root.widgetId] || { w: 200, h: 100 }
    readonly property real entryX: root.stored.x !== undefined ? root.stored.x : 40
    readonly property real entryY: root.stored.y !== undefined ? root.stored.y : 120
    readonly property real entryW: root.stored.w !== undefined ? root.stored.w : root.baseSize.w
    readonly property real entryH: root.stored.h !== undefined ? root.stored.h : root.baseSize.h
    readonly property real contentBaseW: root.baseSize.w
    readonly property real contentBaseH: Math.max(1, root.baseSize.h - 42)
    readonly property var meta: {
        const found = GameStore.available.find(w => w.id === root.widgetId);
        return found || { name: root.widgetId, glyph: "•" };
    }
    readonly property bool pinned: GameStore.isPinned(root.widgetId)
    readonly property bool clickthrough: GameStore.isClickthrough(root.widgetId)
    // Пока оверлей открыт, кликаем даже по click-through виджету — иначе
    // его нельзя ни перетащить, ни вернуть в кликабельное состояние.
    readonly property bool interactive: !root.clickthrough || ShellState.gameOpen
    readonly property bool wantsKeyboard: (root.widgetId === "crosshairSettings"
        || root.widgetId === "notes"
        || root.widgetId === "floatingImage") && root.visible
    readonly property bool headerShown: !root.pinned || ShellState.gameOpen

    readonly property real headerH: root.headerShown ? Math.round(42 * root.s) : 0

    property real dx: 0
    property real dy: 0
    property real dw: 0
    property real dh: 0
    property real reveal: 1
    property bool dragging: false
    property bool resizing: false
    property real pressGX: 0
    property real pressGY: 0
    property real startPxX: 0
    property real startPxY: 0
    property real startPxW: 0
    property real startPxH: 0

    screen: root.screenData
    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "stylishshell-game-widget-" + root.widgetId
    focusable: root.wantsKeyboard
    WlrLayershell.keyboardFocus: root.wantsKeyboard ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
    mask: Region {
        x: root.interactive ? Math.round(card.x) : 0
        y: root.interactive ? Math.round(card.y) : 0
        width: root.interactive ? Math.max(0, Math.round(card.width)) : 0
        height: root.interactive ? Math.max(0, Math.round(card.height)) : 0
    }
    visible: (ShellState.gameOpen && GameStore.isOpen(root.widgetId)) || root.pinned

    Rectangle {
        id: card
        x: Math.round(root.entryX * root.s + root.dx)
        y: Math.round(root.entryY * root.s + root.dy)
        width: Math.max(Math.round(root.minSize.w * root.s), Math.round(root.entryW * root.s + root.dw))
        height: Math.max(Math.round(root.minSize.h * root.s), Math.round(root.entryH * root.s + root.dh))
        radius: Tokens.radius12
        opacity: ((root.pinned && root.clickthrough && !ShellState.gameOpen) ? 0.75 : 1) * (0.55 + 0.45 * root.reveal)
        color: MaterialTheme.surfaceContainer
        border.width: 1
        border.color: MaterialTheme.outlineVariant
        clip: true
        layer.enabled: true
        layer.effect: OpacityMask {
            maskSource: Rectangle {
                width: card.width
                height: card.height
                radius: Tokens.radius12
            }
        }

        HoverHandler { id: headerHover }

        Item {
            id: contentHost
            anchors.fill: parent
            anchors.topMargin: root.headerShown ? root.headerH : 0
            clip: true

            Loader {
                anchors.fill: parent
                sourceComponent: root.widgetId === "resources" ? resourcesContent
                    : root.widgetId === "volumeMixer" ? mixerContent
                    : root.widgetId === "recorder" ? recorderContent
                    : root.widgetId === "notes" ? notesContent
                    : root.widgetId === "floatingImage" ? imageContent
                    : root.widgetId === "fpsLimiter" ? fpsContent
                    : root.widgetId === "crosshairSettings" ? crosshairSettingsContent
                    : null
            }
        }

        Rectangle {
            id: header
            z: 2
            visible: root.headerShown
            anchors { top: parent.top; left: parent.left; right: parent.right }
            height: Math.round(42 * root.s)
            color: MaterialTheme.surfaceContainerHigh

            Row {
                id: headerTitle
                anchors.left: parent.left
                anchors.right: headerButtons.left
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                anchors.leftMargin: Math.round(10 * root.s)
                anchors.rightMargin: Math.round(4 * root.s)
                spacing: Math.round(6 * root.s)

                Symbol {
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.meta.glyph
                    px: Math.round(16 * root.s)
                    color: MaterialTheme.primary
                }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    width: Math.max(0, parent.width - Math.round(24 * root.s))
                    text: root.meta.name
                    elide: Text.ElideRight
                    font.family: Tokens.fontUi
                    font.pixelSize: Math.round(12 * root.s)
                    font.weight: Font.Medium
                    color: MaterialTheme.surfaceInk
                }
            }

            Row {
                id: headerButtons
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                anchors.rightMargin: Math.round(6 * root.s)
                spacing: Math.round(2 * root.s)

                Rectangle {
                    width: Math.round(30 * root.s); height: width; radius: width / 2
                    color: "transparent"
                    Symbol { anchors.centerIn: parent; text: "recenter"; px: Math.round(16 * root.s); color: MaterialTheme.surfaceInk }
                    HoverHandler { cursorShape: Qt.PointingHandCursor }
                    TapHandler { onTapped: GameStore.center(root.widgetId, root.screenData.width, root.screenData.height, root.s) }
                }
                Rectangle {
                    visible: root.pinned
                    width: Math.round(30 * root.s); height: width; radius: width / 2
                    color: "transparent"
                    Symbol { anchors.centerIn: parent; text: "mouse"; px: Math.round(16 * root.s); filled: !root.clickthrough; color: root.clickthrough ? MaterialTheme.surfaceVariantInk : MaterialTheme.primary }
                    HoverHandler { cursorShape: Qt.PointingHandCursor }
                    TapHandler { onTapped: GameStore.toggleClickthrough(root.widgetId) }
                }
                Rectangle {
                    width: Math.round(30 * root.s); height: width; radius: width / 2
                    color: root.pinned ? MaterialTheme.secondaryContainer : "transparent"
                    Symbol { anchors.centerIn: parent; text: "keep"; px: Math.round(16 * root.s); filled: root.pinned; color: MaterialTheme.primary }
                    HoverHandler { cursorShape: Qt.PointingHandCursor }
                    TapHandler { onTapped: GameStore.togglePin(root.widgetId) }
                }
            }

            MouseArea {
                anchors.fill: parent
                anchors.rightMargin: headerButtons.width + Math.round(12 * root.s)
                cursorShape: Qt.OpenHandCursor
                onPressed: (mouse) => {
                    const p = mapToItem(null, mouse.x, mouse.y);
                    root.startPxX = root.entryX * root.s;
                    root.startPxY = root.entryY * root.s;
                    root.pressGX = p.x;
                    root.pressGY = p.y;
                    root.dx = 0;
                    root.dy = 0;
                    root.dragging = true;
                }
                onPositionChanged: (mouse) => {
                    if (!root.dragging) return;
                    const p = mapToItem(null, mouse.x, mouse.y);
                    root.dx = Math.round(p.x - root.pressGX);
                    root.dy = Math.round(p.y - root.pressGY);
                }
                onReleased: {
                    if (!root.dragging) return;
                    root.dragging = false;
                    const nx = (root.startPxX + root.dx) / root.s;
                    const ny = (root.startPxY + root.dy) / root.s;
                    root.dx = 0;
                    root.dy = 0;
                    GameStore.setLayout(root.widgetId, nx, ny, root.entryW, root.entryH);
                }
                onCanceled: {
                    root.dragging = false;
                    root.dx = 0;
                    root.dy = 0;
                }
            }
        }

        Rectangle {
            z: 2
            visible: !root.pinned
            width: Math.round(16 * root.s); height: width; radius: Math.round(5 * root.s)
            anchors.right: parent.right; anchors.bottom: parent.bottom; anchors.margins: Math.round(4 * root.s)
            color: MaterialTheme.surfaceContainerHighest
            Symbol { anchors.centerIn: parent; text: "open_in_full"; px: Math.round(10 * root.s); color: MaterialTheme.primary }
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.SizeFDiagCursor
                onPressed: (mouse) => {
                    const p = mapToItem(null, mouse.x, mouse.y);
                    root.startPxW = root.entryW * root.s;
                    root.startPxH = root.entryH * root.s;
                    root.pressGX = p.x;
                    root.pressGY = p.y;
                    root.dw = 0;
                    root.dh = 0;
                    root.resizing = true;
                }
                onPositionChanged: (mouse) => {
                    if (!root.resizing) return;
                    const p = mapToItem(null, mouse.x, mouse.y);
                    const minW = Math.round(root.minSize.w * root.s);
                    const minH = Math.round(root.minSize.h * root.s);
                    root.dw = Math.max(minW - root.startPxW, Math.round(p.x - root.pressGX));
                    root.dh = Math.max(minH - root.startPxH, Math.round(p.y - root.pressGY));
                }
                onReleased: {
                    if (!root.resizing) return;
                    root.resizing = false;
                    const nw = (root.startPxW + root.dw) / root.s;
                    const nh = (root.startPxH + root.dh) / root.s;
                    root.dw = 0;
                    root.dh = 0;
                    GameStore.setLayout(root.widgetId, root.entryX, root.entryY, nw, nh);
                }
                onCanceled: {
                    root.resizing = false;
                    root.dw = 0;
                    root.dh = 0;
                }
            }
        }
    }

    Component { id: resourcesContent; ResourcesContent {} }
    Component { id: mixerContent; MixerContent {} }
    Component { id: recorderContent; RecorderContent {} }
    Component { id: notesContent; NotesContent {} }
    Component { id: imageContent; ImageContent {} }
    Component { id: fpsContent; FpsContent {} }
    Component { id: crosshairSettingsContent; CrosshairSettingsContent {} }
}
