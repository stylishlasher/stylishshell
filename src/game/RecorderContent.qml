import QtQuick
import "../theme"
import "../components"
import "../services"

Item {
    id: root

    property int elapsed: 0

    function clock(seconds) {
        const m = Math.floor(seconds / 60);
        const s = seconds % 60;
        return (m < 10 ? "0" : "") + m + ":" + (s < 10 ? "0" : "") + s;
    }

    Connections {
        target: Recorder
        function onRunningChanged() { if (Recorder.running) root.elapsed = 0; }
    }

    Timer {
        running: Recorder.running
        interval: 1000
        repeat: true
        onTriggered: root.elapsed += 1
    }

    Column {
        anchors.fill: parent
        anchors.margins: 12
        spacing: 10

        Row {
            width: parent.width
            spacing: 8
            Rectangle {
                width: 10; height: 10; radius: 5
                anchors.verticalCenter: parent.verticalCenter
                color: Recorder.running ? MaterialTheme.error : MaterialTheme.surfaceVariantInk
            }
            Lb {
                anchors.verticalCenter: parent.verticalCenter
                text: Recorder.running ? "recording" : "ready"
                color: Recorder.running ? MaterialTheme.error : MaterialTheme.primary
                px: 9
            }
            Item { width: Math.max(0, parent.width - 150); height: 1 }
            Num {
                anchors.verticalCenter: parent.verticalCenter
                text: root.clock(root.elapsed)
                font.pixelSize: 22
                color: Recorder.running ? MaterialTheme.error : MaterialTheme.surfaceInk
            }
        }

        Rectangle {
            width: parent.width
            height: 48
            radius: Tokens.radius12
            color: Recorder.running ? MaterialTheme.errorContainer : MaterialTheme.primaryContainer

            Row {
                anchors.centerIn: parent
                spacing: 8
                Symbol {
                    anchors.verticalCenter: parent.verticalCenter
                    text: Recorder.running ? "stop_circle" : "screen_record"
                    px: 20
                    filled: true
                    color: Recorder.running ? MaterialTheme.errorContainerInk : MaterialTheme.primaryContainerInk
                }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: Recorder.running ? "stop recording" : "start recording"
                    font.family: Tokens.fontUi
                    font.pixelSize: 13
                    font.weight: Font.Medium
                    color: Recorder.running ? MaterialTheme.errorContainerInk : MaterialTheme.primaryContainerInk
                }
            }

            HoverHandler { cursorShape: Qt.PointingHandCursor }
            TapHandler { onTapped: Recorder.toggle() }
        }

        Lb {
            width: parent.width
            text: Recorder.lastFile || "gpu-screen-recorder · ~/.local/state/stylishshell/recordings"
            elide: Text.ElideMiddle
            px: 8
        }
        Lb {
            width: parent.width
            visible: Recorder.error !== ""
            text: Recorder.error
            color: MaterialTheme.error
            elide: Text.ElideRight
            px: 8
        }
    }
}
