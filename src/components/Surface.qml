import QtQuick
import "../theme"

// Плотная поверхность. Никакой прозрачности: цвет — только из тональной лестницы M3.
Rectangle {
    id: root

    property int level: 2
    property bool outlined: false

    color: MaterialTheme.surfaceFor(root.level)
    radius: 0
    border.width: root.outlined ? 1 : 0
    border.color: MaterialTheme.outlineVariant
    antialiasing: true
}
