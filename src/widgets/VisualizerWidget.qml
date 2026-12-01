import QtQuick
import QtQuick.Layouts
import "../theme"
import "../components"
import "../services"

Item {
    id: root
    anchors.fill: parent

    property string mode: "dots"

    ColumnLayout {
        anchors.fill: parent
        spacing: 4

        RowLayout {
            Layout.fillWidth: true
            Lb { text: "cava · spectrum"; color: MaterialTheme.primary; px: 9 }
            Item { Layout.fillWidth: true }
            Repeater {
                model: ["dots", "bars", "wave"]
                Rectangle {
                    required property string modelData
                    Layout.preferredWidth: 44
                    Layout.preferredHeight: 22
                    radius: Tokens.radius6
                    color: root.mode === modelData ? MaterialTheme.primaryContainer : "transparent"
                    Text {
                        anchors.centerIn: parent
                        text: modelData
                        font.family: Tokens.fontMono
                        font.pixelSize: 8
                        color: root.mode === modelData ? MaterialTheme.primaryContainerInk : MaterialTheme.surfaceVariantInk
                    }
                    HoverHandler { cursorShape: Qt.PointingHandCursor }
                    TapHandler { onTapped: root.mode = modelData }
                }
            }
        }

        Visualizer {
            Layout.fillWidth: true
            Layout.fillHeight: true
            bars: Cava.bars
            mode: root.mode
            columns: 18
            rows: 10
        }
    }
}
