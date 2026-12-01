import QtQuick
import "../theme"

// Разделитель: 1px outlineVariant. Единственная допустимая обводка в спокойном состоянии.
Rectangle {
    id: root

    property bool vertical: false

    width: root.vertical ? 1 : parent ? parent.width : 0
    height: root.vertical ? (parent ? parent.height : 0) : 1
    color: MaterialTheme.outlineVariant
}
