import QtQuick
import "../theme"
import "../components"
import "../services"

Item {
    id: root

    Row {
        anchors.fill: parent
        spacing: 14

        Rectangle {
            width: Math.min(parent.height, 160)
            height: width
            radius: Tokens.radius12
            color: MaterialTheme.surfaceContainerHighest
            clip: true
            Image {
                anchors.fill: parent
                source: Media.artUrl
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                visible: status === Image.Ready
            }
            Icon {
                anchors.centerIn: parent
                visible: Media.artUrl === ""
                text: "\u{F057E}"
                px: 34
                color: MaterialTheme.surfaceVariantInk
            }
        }

        Column {
            width: parent.width - parent.height - 14
            anchors.verticalCenter: parent.verticalCenter
            spacing: 4

            Lb { text: Media.player ? "now playing · " + Media.identity : "media · idle"; color: MaterialTheme.primary; px: 9; elide: Text.ElideRight; width: parent.width }
            Text {
                width: parent.width
                text: Media.player ? (Media.title || "unknown title") : "nothing on"
                elide: Text.ElideRight
                font.family: Tokens.fontUi
                font.pixelSize: 19
                font.weight: Font.DemiBold
                color: MaterialTheme.surfaceInk
            }
            Text {
                width: parent.width
                text: Media.player ? (Media.artist || "unknown artist") : "mpris"
                elide: Text.ElideRight
                font.family: Tokens.fontUi
                font.pixelSize: 12
                color: MaterialTheme.surfaceVariantInk
            }
            Seg { width: parent.width; height: 3; n: 24; f: Media.progress(); segmentSpacing: 2 }
            Row {
                spacing: 16
                Icon {
                    text: "\u{F04AE}"
                    px: 15
                    color: Media.player && Media.player.canGoPrevious ? MaterialTheme.surfaceInk : MaterialTheme.disabledLayer
                    HoverHandler { cursorShape: Qt.PointingHandCursor }
                    TapHandler { onTapped: Media.previous() }
                }
                Icon {
                    text: Media.playing ? "\u{F03E4}" : "\u{F040A}"
                    px: 21
                    color: Media.player ? MaterialTheme.primary : MaterialTheme.disabledLayer
                    HoverHandler { cursorShape: Qt.PointingHandCursor }
                    TapHandler { onTapped: Media.toggle() }
                }
                Icon {
                    text: "\u{F04AD}"
                    px: 15
                    color: Media.player && Media.player.canGoNext ? MaterialTheme.surfaceInk : MaterialTheme.disabledLayer
                    HoverHandler { cursorShape: Qt.PointingHandCursor }
                    TapHandler { onTapped: Media.next() }
                }
            }
            Item { width: 1; height: 4 }
            Visualizer {
                width: parent.width
                height: 34
                bars: Cava.bars
                mode: "dots"
                columns: 16
                rows: 6
            }
        }
    }
}
