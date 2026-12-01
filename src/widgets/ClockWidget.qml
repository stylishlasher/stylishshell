import Quickshell
import QtQuick
import "../theme"
import "../components"

Item {
    id: root
    anchors.fill: parent
    SystemClock { id: clock; precision: SystemClock.Minutes }

    Column {
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        spacing: 0

        Num { text: Qt.formatTime(clock.date, "HH:mm"); font.pixelSize: 76 }
        Lb { text: Qt.locale("en_US").toString(clock.date, "dddd · d MMMM").toUpperCase(); px: 11 }
        Lb {
            text: {
                const h = clock.date.getHours();
                return h < 5 ? "good night" : h < 12 ? "good morning" : h < 18 ? "good afternoon" : "good evening";
            }
            color: MaterialTheme.primary
            px: 10
        }
    }
}
