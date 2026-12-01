import QtQuick
import "../theme"
import "../components"
import "."

// Обёртка виджета: поверхность, drag/resize в edit mode, Loader по типу.
// Desktop-слой — одно fullscreen-окно, поэтому mapToItem(null, ...)
// даёт глобальные координаты и drag не зависит от позиции виджета.
Rectangle {
    id: root

    property var widgetData: null
    property bool editMode: false
    property real scale: 1
    property var sources: ({})

    readonly property real baseX: root.widgetData ? root.widgetData.x * root.scale : 0
    readonly property real baseY: root.widgetData ? root.widgetData.y * root.scale : 0
    readonly property real baseW: root.widgetData ? root.widgetData.w * root.scale : 0
    readonly property real baseH: root.widgetData ? root.widgetData.h * root.scale : 0
    readonly property var meta: root.widgetData ? (WidgetStore.meta[root.widgetData.type] || { w: 320, h: 220 }) : { w: 320, h: 220 }
    readonly property real contentBaseW: Math.max(1, root.meta.w - 28)
    readonly property real contentBaseH: Math.max(1, root.meta.h - 28)
    readonly property real minW: root.scale * 160
    readonly property real minH: root.scale * 100

    property real dx: 0
    property real dy: 0
    property real dw: 0
    property real dh: 0
    property real pressGX: 0
    property real pressGY: 0
    property real startPxX: 0
    property real startPxY: 0
    property real startPxW: 0
    property real startPxH: 0

    x: root.baseX + root.dx
    y: root.baseY + root.dy
    width: Math.max(root.minW, root.baseW + root.dw)
    height: Math.max(root.minH, root.baseH + root.dh)
    radius: Tokens.radius18
    color: MaterialTheme.surfaceContainer
    clip: true

    Behavior on x { enabled: !drag.pressed; NumberAnimation { duration: Motion.duration(Motion.fast) } }
    Behavior on y { enabled: !drag.pressed; NumberAnimation { duration: Motion.duration(Motion.fast) } }
    Behavior on width { enabled: !resize.pressed; NumberAnimation { duration: Motion.duration(Motion.fast) } }
    Behavior on height { enabled: !resize.pressed; NumberAnimation { duration: Motion.duration(Motion.fast) } }

    Item {
        anchors.fill: parent
        anchors.margins: root.scale * 14
        clip: true

        Loader {
            id: content
            width: root.contentBaseW
            height: root.contentBaseH
            scale: Math.min(parent.width / root.contentBaseW, parent.height / root.contentBaseH)
            transformOrigin: Item.TopLeft
            sourceComponent: root.widgetData ? (root.sources[root.widgetData.type] ?? null) : null
        }
    }

    // edit overlay: drag
    MouseArea {
        id: drag
        anchors.fill: parent
        anchors.rightMargin: root.editMode ? root.scale * 18 : 0
        anchors.bottomMargin: root.editMode ? root.scale * 18 : 0
        enabled: root.editMode
        cursorShape: Qt.OpenHandCursor

        onPressed: (mouse) => {
            const p = mapToItem(null, mouse.x, mouse.y);
            root.startPxX = root.baseX;
            root.startPxY = root.baseY;
            root.pressGX = p.x;
            root.pressGY = p.y;
            root.dx = 0;
            root.dy = 0;
        }
        onPositionChanged: (mouse) => {
            if (!pressed) return;
            const p = mapToItem(null, mouse.x, mouse.y);
            root.dx = Math.round(p.x - root.pressGX);
            root.dy = Math.round(p.y - root.pressGY);
        }
        onReleased: {
            if (!root.widgetData) {
                root.dx = 0;
                root.dy = 0;
                return;
            }
            const nx = (root.startPxX + root.dx) / root.scale;
            const ny = (root.startPxY + root.dy) / root.scale;
            root.dx = 0;
            root.dy = 0;
            WidgetStore.move(root.widgetData.id, nx, ny);
        }
        onCanceled: {
            root.dx = 0;
            root.dy = 0;
        }
    }

    // resize handle
    Rectangle {
        visible: root.editMode
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        width: root.scale * 18
        height: width
        color: MaterialTheme.surfaceContainerHighest
        radius: root.scale * 6

        Text {
            anchors.centerIn: parent
            text: "↘"
            font.pixelSize: root.scale * 12
            color: MaterialTheme.primary
        }

        MouseArea {
            id: resize
            anchors.fill: parent
            cursorShape: Qt.SizeFDiagCursor

            onPressed: (mouse) => {
                const p = mapToItem(null, mouse.x, mouse.y);
                root.startPxW = root.baseW;
                root.startPxH = root.baseH;
                root.pressGX = p.x;
                root.pressGY = p.y;
                root.dw = 0;
                root.dh = 0;
            }
            onPositionChanged: (mouse) => {
                if (!pressed) return;
                const p = mapToItem(null, mouse.x, mouse.y);
                root.dw = Math.max(root.minW - root.startPxW, Math.round(p.x - root.pressGX));
                root.dh = Math.max(root.minH - root.startPxH, Math.round(p.y - root.pressGY));
            }
            onReleased: {
                if (!root.widgetData) {
                    root.dw = 0;
                    root.dh = 0;
                    return;
                }
                const nw = (root.startPxW + root.dw) / root.scale;
                const nh = (root.startPxH + root.dh) / root.scale;
                root.dw = 0;
                root.dh = 0;
                WidgetStore.resize(root.widgetData.id, nw, nh);
            }
            onCanceled: {
                root.dw = 0;
                root.dh = 0;
            }
        }
    }

    // remove in edit mode
    Rectangle {
        visible: root.editMode
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: root.scale * 8
        width: root.scale * 22
        height: width
        radius: width / 2
        color: MaterialTheme.errorContainer

        Text {
            anchors.centerIn: parent
            text: "×"
            font.pixelSize: root.scale * 14
            color: MaterialTheme.errorContainerInk
        }

        HoverHandler { cursorShape: Qt.PointingHandCursor }
        TapHandler { onTapped: if (root.widgetData) WidgetStore.remove(root.widgetData.id) }
    }
}
