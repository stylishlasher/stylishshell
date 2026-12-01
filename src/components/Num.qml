import QtQuick
import "../theme"

// Цифры и короткие слова: Doto, круглые точки, не мельче 26px.
// Отрицательные поля компенсируют line-height для плотной dot-matrix посадки.
Text {
    id: root

    textFormat: Text.PlainText
    readonly property real lead: -0.175 * root.font.pixelSize

    font.family: Tokens.fontDisplay
    font.pixelSize: 44
    font.weight: Font.Black
    font.variableAxes: ({ "ROND": 100, "wght": 900 })
    topPadding: root.lead
    bottomPadding: root.lead
    color: MaterialTheme.surfaceInk
    horizontalAlignment: Text.AlignLeft
}
