import QtQuick
import "../theme"
import "../components"

Item {
    id: root
    anchors.fill: parent
    CalendarMini {
        width: parent.width
        height: parent.height
        scale: Math.max(0.7, width / 304)
        today: new Date()
    }
}
