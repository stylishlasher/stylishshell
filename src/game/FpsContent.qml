import QtQuick
import "../theme"
import "../components"

Item {
    id: root
    property int cap: 60
    Column {
        anchors.fill: parent
        anchors.margins: 12
        spacing: 8
        Lb { text: "fps limiter"; color: MaterialTheme.primary; px: 9 }
        Row {
            spacing: 6
            Repeater {
                model: [60, 120, 144, 240]
                SignalButton {
                    required property int modelData
                    label: modelData
                    selected: root.cap === modelData
                    onClicked: root.cap = modelData
                }
            }
        }
        Lb { text: "target " + root.cap + " fps · engine hook in phase 9"; px: 9 }
    }
}
