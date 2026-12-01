import QtQuick
import "../theme"
import "../components"
import "../services"

Item {
    id: root

    Column {
        anchors.fill: parent
        spacing: 6

        Row {
            width: parent.width
            Lb { text: "equalizer"; color: MaterialTheme.primary; px: 9 }
            Item { width: Math.max(0, parent.width - 150); height: 1 }
            Lb {
                text: Equalizer.engine ? "serpantinum-audio" : "engine off"
                color: Equalizer.engine ? MaterialTheme.primary : MaterialTheme.surfaceVariantInk
                px: 9
            }
        }

        Text {
            width: parent.width
            visible: !Equalizer.available
            text: "serpantinum-audio not installed"
            wrapMode: Text.WordWrap
            font.family: Tokens.fontUi
            font.pixelSize: 11
            color: MaterialTheme.surfaceVariantInk
        }

        Column {
            width: parent.width
            spacing: 4
            Repeater {
                model: Object.keys(Equalizer.presets)
                Rectangle {
                    required property string modelData
                    width: parent.width
                    height: 28
                    radius: Tokens.radius6
                    color: Equalizer.preset === modelData ? MaterialTheme.secondaryContainer : MaterialTheme.surfaceContainerHigh
                    Row {
                        anchors.fill: parent
                        anchors.margins: 8
                        Lb {
                            text: Equalizer.presets[modelData].name
                            color: Equalizer.preset === modelData ? MaterialTheme.secondaryContainerInk : MaterialTheme.surfaceInk
                            px: 10
                        }
                        Item { width: Math.max(0, parent.width - 110); height: 1 }
                        Lb {
                            text: Equalizer.engine ? "apply" : "—"
                            color: Equalizer.engine ? MaterialTheme.primary : MaterialTheme.surfaceVariantInk
                            px: 9
                        }
                    }
                    HoverHandler { cursorShape: Equalizer.engine ? Qt.PointingHandCursor : Qt.ArrowCursor }
                    TapHandler { enabled: Equalizer.engine; onTapped: Equalizer.setPreset(modelData) }
                }
            }
        }

        Text {
            width: parent.width
            visible: Equalizer.available && !Equalizer.engine
            text: "start the daemon: serpantinum-audio start"
            wrapMode: Text.WordWrap
            font.family: Tokens.fontMono
            font.pixelSize: 9
            color: MaterialTheme.outline
        }

        Text {
            width: parent.width
            visible: Equalizer.lastError !== ""
            text: Equalizer.lastError
            elide: Text.ElideRight
            font.family: Tokens.fontMono
            font.pixelSize: 9
            color: MaterialTheme.error
        }
    }
}
