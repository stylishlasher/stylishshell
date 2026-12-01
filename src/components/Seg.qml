import QtQuick
import "../theme"

// Сегментная шкала: n сегментов, горит доля f.
Grid {
    id: root

    property int n: 12
    property real f: 0
    property bool vertical: false
    property color inkFor: MaterialTheme.primary
    property color offColor: MaterialTheme.surfaceContainerHighest
    property int segmentSpacing: 3

    columns: root.vertical ? 1 : root.n
    spacing: root.segmentSpacing
    readonly property int lit: Math.round(root.n * Math.max(0, Math.min(1, root.f)))

    Repeater {
        model: root.n

        Rectangle {
            required property int index
            readonly property int k: root.vertical ? root.n - 1 - index : index
            width: root.vertical ? root.width : (root.width - (root.n - 1) * root.spacing) / root.n
            height: root.vertical ? (root.height - (root.n - 1) * root.spacing) / root.n : root.height
            radius: Math.min(width, height) / 2
            color: root.k < root.lit ? root.inkFor : root.offColor
            antialiasing: true
        }
    }
}
