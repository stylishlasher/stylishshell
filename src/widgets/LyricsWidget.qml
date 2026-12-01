import QtQuick
import "../theme"
import "../components"
import "../services"

Item {
    id: root

    Column {
        anchors.fill: parent
        spacing: 7

        Row {
            width: parent.width
            Lb { text: "lyrics"; color: MaterialTheme.primary; px: 9 }
            Item { width: Math.max(0, parent.width - 150); height: 1 }
            Lb { text: Lyrics.ok ? Lyrics.source : "lrclib"; px: 8; elide: Text.ElideRight }
        }

        Column {
            width: parent.width
            spacing: 3
            visible: Lyrics.displayLines.length > 0

            Repeater {
                model: Lyrics.displayLines.slice(0, 5)

                Text {
                    required property string modelData
                    required property int index
                    width: parent.width
                    text: modelData
                    wrapMode: Text.Wrap
                    maximumLineCount: 2
                    elide: Text.ElideRight
                    font.family: Tokens.fontUi
                    font.pixelSize: index === Lyrics.displayActive ? 16 : 11
                    font.weight: index === Lyrics.displayActive ? Font.DemiBold : Font.Normal
                    color: index === Lyrics.displayActive ? MaterialTheme.primary : MaterialTheme.surfaceVariantInk
                    opacity: Math.abs(index - Lyrics.displayActive) > 1 ? 0.5 : 1
                    Behavior on color { ColorAnimation { duration: Motion.duration(Motion.fast) } }
                    Behavior on opacity { NumberAnimation { duration: Motion.duration(Motion.fast) } }
                }
            }
        }

        Text {
            width: parent.width
            visible: Lyrics.displayLines.length === 0
            text: Lyrics.loading ? "searching lyrics…"
                : Lyrics.instrumental ? "instrumental"
                : Media.player ? "no lyrics found" : "nothing playing"
            wrapMode: Text.Wrap
            font.family: Tokens.fontUi
            font.pixelSize: 12
            color: MaterialTheme.surfaceVariantInk
        }

        Item { width: 1; height: 1 }

        Text {
            width: parent.width
            text: Media.player ? (Media.title || "") + " · " + (Media.artist || "") : ""
            elide: Text.ElideRight
            font.family: Tokens.fontUi
            font.pixelSize: 10
            color: MaterialTheme.outline
        }
    }
}
