import QtQuick
import "../theme"

// Nerd Font иконка.
Text {
    id: root

    property real px: Tokens.iconMd

    textFormat: Text.PlainText
    font.family: Tokens.fontIcon
    font.pixelSize: root.px
    color: MaterialTheme.surfaceInk
    verticalAlignment: Text.AlignVCenter
    horizontalAlignment: Text.AlignHCenter
}
