import QtQuick
import "../theme"

// Слой состояния поверх поверхности: hover / focus / pressed / selected.
// Он не влияет на layout и не перехватывает мышь.
Rectangle {
    id: root

    property bool hovered: false
    property bool focused: false
    property bool pressed: false
    property bool selected: false
    property bool active: true
    property bool danger: false

    color: !root.active ? "transparent"
         : root.pressed ? (root.danger ? MaterialTheme.alpha(MaterialTheme.error, 0.16) : MaterialTheme.pressedLayer)
         : root.selected ? MaterialTheme.selectedLayer
         : root.focused ? MaterialTheme.focusLayer
         : root.hovered ? MaterialTheme.hoverLayer
         : "transparent"
    visible: root.active && (root.hovered || root.focused || root.pressed || root.selected)
    antialiasing: true
    Behavior on color { ColorAnimation { duration: Motion.duration(Motion.fast) } }
}
