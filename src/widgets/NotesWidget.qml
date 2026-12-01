import QtQuick
import "../theme"
import "../components"
import "."

Item {
    id: root

    Column {
        anchors.fill: parent
        spacing: 6

        Lb { text: "notes"; color: MaterialTheme.primary; px: 9 }

        Rectangle {
            width: parent.width
            height: parent.height - 26
            radius: Tokens.radius6
            color: MaterialTheme.surfaceContainerHigh

            Text {
                anchors.fill: parent
                anchors.margins: 10
                visible: WidgetStore.notes.length === 0
                text: "write something…"
                font.family: Tokens.fontUi
                font.pixelSize: 12
                color: MaterialTheme.surfaceVariantInk
            }

            TextEdit {
                anchors.fill: parent
                anchors.margins: 10
                text: WidgetStore.notes
                onTextChanged: if (text !== WidgetStore.notes) WidgetStore.setNotes(text)
                textFormat: TextEdit.PlainText
                activeFocusOnPress: true
                wrapMode: TextEdit.Wrap
                font.family: Tokens.fontUi
                font.pixelSize: 12
                color: MaterialTheme.surfaceInk
                selectionColor: MaterialTheme.primaryContainer
                selectByMouse: true
            }
        }
    }
}
