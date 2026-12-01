import QtQuick
import "../theme"
import "../components"
import "../services"

Item {
    id: root

    Column {
        anchors.fill: parent
        spacing: 6

        Row {
            spacing: 10
            Text {
                text: Weather.ok ? Weather.weatherSymbol(Weather.current.code) : "·"
                font.pixelSize: 34
                color: MaterialTheme.primary
            }
            Column {
                anchors.verticalCenter: parent.verticalCenter
                Num { text: Weather.ok ? Math.round(Weather.current.temp) + "°" : "--"; font.pixelSize: 42 }
                Lb { text: Weather.ok ? Weather.weatherName(Weather.current.code) : "weather"; px: 9 }
            }
        }

        Lb { text: Weather.city || "location unavailable"; px: 9 }
        Divider { width: parent.width }
        Row {
            width: parent.width
            spacing: 4
            Repeater {
                model: Weather.hourly.slice(0, 5)
                Column {
                    required property var modelData
                    width: (parent.width - 16) / 5
                    spacing: 1
                    Lb { text: Weather.hourLabel(modelData.time); horizontalAlignment: Text.AlignHCenter; width: parent.width; px: 8 }
                    Text { text: Weather.weatherSymbol(modelData.code); horizontalAlignment: Text.AlignHCenter; width: parent.width; font.pixelSize: 14; color: MaterialTheme.primary }
                    Num { text: Math.round(modelData.temp) + "°"; horizontalAlignment: Text.AlignHCenter; width: parent.width; font.pixelSize: 15 }
                }
            }
        }
    }
}
