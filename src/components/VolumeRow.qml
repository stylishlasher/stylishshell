import QtQuick
import "../theme"
import "../services"

// Строка громкости приложения для игрового микшера.
Item {
    id: root

    property var node: null
    property string label: Audio.streamName(root.node)
    property color accent: MaterialTheme.primary

    width: 260
    height: 42

    Row {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        spacing: 8
        Lb { text: root.label; px: 9; width: parent.width - 50; elide: Text.ElideRight }
        Lb { text: root.node && root.node.audio ? Math.round(root.node.audio.volume * 100) + "%" : "—"; color: root.accent; px: 9 }
    }

    Rectangle {
        id: track
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: 3
        radius: 2
        color: MaterialTheme.surfaceContainerHighest

        Rectangle {
            width: parent.width * Math.max(0, Math.min(1, root.node && root.node.audio ? root.node.audio.volume : 0))
            height: parent.height
            radius: parent.radius
            color: root.node && root.node.audio && root.node.audio.muted ? MaterialTheme.surfaceVariantInk : root.accent
            Behavior on width { NumberAnimation { duration: Motion.duration(Motion.fast); easing.type: Easing.BezierSpline; easing.bezierCurve: Motion.emphasizedDecelerate } }
        }

        MouseArea {
            anchors.fill: parent
            enabled: !!root.node
            cursorShape: Qt.PointingHandCursor
            onPressed: (mouse) => {
                if (root.node && root.node.audio) Audio.setStreamVolume(root.node, mouse.x / width);
            }
            onPositionChanged: (mouse) => { if (pressed && root.node && root.node.audio) Audio.setStreamVolume(root.node, mouse.x / width); }
        }
    }
}
