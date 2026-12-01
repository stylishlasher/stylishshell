import QtQuick
import "../theme"
import "../components"
import "../services"

// Микшер как в end-4: мастер-громкость + приложения.
Item {
    id: root

    Column {
        anchors.fill: parent
        anchors.margins: 12
        spacing: 10

        Row {
            width: parent.width
            spacing: 8
            Symbol {
                anchors.verticalCenter: parent.verticalCenter
                text: Audio.muted ? "volume_off" : "volume_up"
                px: 17
                color: Audio.muted ? MaterialTheme.error : MaterialTheme.primary
            }
            Lb { anchors.verticalCenter: parent.verticalCenter; text: "output"; px: 9; color: MaterialTheme.primary }
            Item { width: Math.max(0, parent.width - 170); height: 1 }
            Lb { anchors.verticalCenter: parent.verticalCenter; text: Math.round(Audio.volume * 100) + "%"; px: 9; color: MaterialTheme.surfaceInk }
        }

        Rectangle {
            id: masterTrack
            width: parent.width
            height: 4
            radius: 2
            color: MaterialTheme.surfaceContainerHighest

            Rectangle {
                width: parent.width * Math.max(0, Math.min(1, Audio.volume))
                height: parent.height
                radius: parent.radius
                color: Audio.muted ? MaterialTheme.surfaceVariantInk : MaterialTheme.primary
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onPressed: (mouse) => Audio.setVolume(Math.max(0, Math.min(1, mouse.x / width)))
                onPositionChanged: (mouse) => { if (pressed) Audio.setVolume(Math.max(0, Math.min(1, mouse.x / width))); }
            }
        }

        Row {
            width: parent.width
            spacing: 6
            Rectangle {
                width: root.px(58); height: 26; radius: height / 2
                color: Audio.muted ? MaterialTheme.secondaryContainer : MaterialTheme.surfaceContainerHigh
                Row {
                    anchors.centerIn: parent
                    spacing: 4
                    Symbol { anchors.verticalCenter: parent.verticalCenter; text: Audio.muted ? "volume_off" : "volume_mute"; px: 13; color: Audio.muted ? MaterialTheme.secondaryContainerInk : MaterialTheme.surfaceVariantInk }
                    Lb { anchors.verticalCenter: parent.verticalCenter; text: "mute"; px: 8 }
                }
                HoverHandler { cursorShape: Qt.PointingHandCursor }
                TapHandler { onTapped: Audio.toggleMute() }
            }
            Lb { anchors.verticalCenter: parent.verticalCenter; text: Audio.streams.length + " apps"; px: 8 }
        }

        Rectangle { width: parent.width; height: 1; color: MaterialTheme.outlineVariant; opacity: 0.6 }

        Repeater {
            model: Audio.streams
            VolumeRow {
                required property var modelData
                node: modelData
                width: parent.width
            }
        }

        Text {
            visible: Audio.streams.length === 0
            text: "no application streams"
            font.family: Tokens.fontUi
            font.pixelSize: 11
            color: MaterialTheme.surfaceVariantInk
        }
    }

    function px(value) { return Math.round(value); }
}
