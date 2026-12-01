pragma Singleton

import QtQuick
import Quickshell

// Движение: только дискретные токены, без линейных анимаций.
// reduce — доступность; speed — множитель скорости в настройках.
Item {
    id: root

    readonly property int fast: 120
    readonly property int normal: 220
    readonly property int slow: 380
    readonly property int panel: 420
    readonly property int stagger: 30

    // emphasized-decelerate / emphasized-accelerate
    readonly property var emphasizedDecelerate: [0.05, 0.7, 0.1, 1.0, 1.0, 1.0]
    readonly property var emphasizedAccelerate: [0.3, 0.0, 0.8, 0.15, 1.0, 1.0]

    // spring для выезда панелей
    readonly property real springStiffness: 380
    readonly property real springDamping: 34
    readonly property real springMass: 1

    property bool reduce: false
    property real speed: 1.0

    function duration(ms) {
        if (root.reduce) return 1;
        return Math.max(1, Math.round(ms / Math.max(0.25, root.speed)));
    }

    function delay(ms) {
        return root.reduce ? 0 : root.duration(ms);
    }
}
