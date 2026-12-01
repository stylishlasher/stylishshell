import QtQuick
import "../theme"
import "../components"
import "../widgets"

Item {
    id: root
    Column {
        anchors.fill: parent
        anchors.margins: 10
        spacing: 6
        Lb { text: "game notes"; color: MaterialTheme.primary; px: 9 }
        Rectangle {
            width: parent.width
            height: parent.height - 20
            radius: Tokens.radius6
            color: MaterialTheme.surfaceContainerHigh
            TextEdit {
                anchors.fill: parent
                anchors.margins: 8
                text: WidgetStore.notes
                onTextChanged: if (text !== WidgetStore.notes) WidgetStore.setNotes(text)
                textFormat: TextEdit.PlainText
                activeFocusOnPress: true
                wrapMode: TextEdit.Wrap
                font.family: Tokens.fontUi
                font.pixelSize: 12
                color: MaterialTheme.surfaceInk
                selectByMouse: true
            }
        }
    }
}
