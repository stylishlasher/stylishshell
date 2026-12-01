import QtQuick
import "../theme"
import "../components"

Item {
    id: root
    property string source: ""
    Column {
        anchors.fill: parent
        anchors.margins: 10
        spacing: 6
        Rectangle {
            width: parent.width; height: 28; radius: Tokens.radius6; color: MaterialTheme.surfaceContainerHigh
            TextInput {
                anchors.fill: parent; anchors.margins: 6
                verticalAlignment: TextInput.AlignVCenter
                text: root.source
                font.family: Tokens.fontMono; font.pixelSize: 10; color: MaterialTheme.surfaceInk
                activeFocusOnPress: true
                onAccepted: root.source = text
                selectByMouse: true
            }
        }
        Image {
            width: parent.width; height: parent.height - 40
            source: root.source
            fillMode: Image.PreserveAspectFit
            asynchronous: true
            visible: root.source !== ""
        }
        Text { visible: root.source === ""; text: "paste an image URL or path"; font.family: Tokens.fontUi; font.pixelSize: 11; color: MaterialTheme.surfaceVariantInk }
    }
}
