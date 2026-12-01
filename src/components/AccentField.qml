import QtQuick
import "../theme"

// Hex-поле для ручного акцента: свотч + ввод #RRGGBB.
Row {
    id: cf
    property string value: "#000000"
    signal applied(string value)
    spacing: 6

    Rectangle {
        width: 26; height: width; radius: Tokens.radius6
        color: cf.value
        border.width: 1
        border.color: MaterialTheme.outlineVariant
    }
    Rectangle {
        width: 160; height: 28; radius: Tokens.radius6
        color: MaterialTheme.surfaceContainerHigh
        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 8
            anchors.rightMargin: 8
            verticalAlignment: TextInput.AlignVCenter
            text: cf.value
            selectByMouse: true
            activeFocusOnPress: true
            font.family: Tokens.fontMono
            font.pixelSize: 11
            color: MaterialTheme.surfaceInk
            selectionColor: MaterialTheme.primary
            selectedTextColor: MaterialTheme.surface
            onEditingFinished: cf.applied(text)
            onAccepted: cf.applied(text)
        }
    }
}
