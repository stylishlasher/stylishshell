import QtQuick
import "../theme"

// Material Symbols Rounded: иконки интерфейса.
Text {
    id: root
    property real px: Tokens.iconMd
    property bool filled: false

    textFormat: Text.PlainText
    font.family: "Material Symbols Rounded"
    font.pixelSize: root.px
    font.variableAxes: ({ "FILL": root.filled ? 1 : 0, "wght": 500, "GRAD": 0, "opsz": 24 })
    color: MaterialTheme.surfaceInk
    horizontalAlignment: Text.AlignHCenter
    verticalAlignment: Text.AlignVCenter
}
