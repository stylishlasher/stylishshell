import QtQuick
import "../theme"
import "../components"

Item {
    id: root
    anchors.fill: parent

    property int total: 25 * 60
    property int remaining: total
    property bool running: false

    Timer {
        interval: 1000
        repeat: true
        running: root.running
        onTriggered: {
            if (root.remaining > 0) root.remaining--;
            else root.running = false;
        }
    }

    function label() {
        const m = Math.floor(root.remaining / 60);
        const s = root.remaining % 60;
        return String(m).padStart(2, "0") + ":" + String(s).padStart(2, "0");
    }

    Column {
        anchors.centerIn: parent
        spacing: 6

        Lb { anchors.horizontalCenter: parent.horizontalCenter; text: root.remaining === 0 ? "done" : "focus"; color: MaterialTheme.primary; px: 9 }
        Num { anchors.horizontalCenter: parent.horizontalCenter; text: root.label(); font.pixelSize: 58 }
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 8
            SignalButton {
                label: root.running ? "pause" : "start"
                accent: true
                onClicked: root.running = !root.running
            }
            SignalButton {
                label: "reset"
                onClicked: {
                    root.running = false;
                    root.remaining = root.total;
                }
            }
        }
    }
}
