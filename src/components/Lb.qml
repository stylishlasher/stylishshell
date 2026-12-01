import QtQuick
import "../theme"

// Метка: Space Mono, капс, tracking .14em.
Text {
    id: root

    property real px: Tokens.font12

    textFormat: Text.PlainText
    font.family: Tokens.fontMono
    font.pixelSize: root.px
    font.letterSpacing: root.px * Tokens.labelTracking
    font.capitalization: Font.AllUppercase
    color: MaterialTheme.surfaceVariantInk
}
