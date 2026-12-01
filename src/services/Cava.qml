pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Один cava-процесс на весь шелл. Запускается только когда играет музыка.
Item {
    id: root

    property bool active: false
    property var bars: [0, 0, 0, 0, 0, 0, 0, 0]

    Process {
        id: cava
        running: root.active
        command: ["cava", "-p", Qt.resolvedUrl("cava.conf").toString().replace("file://", "")]
        stdout: SplitParser {
            onRead: (line) => {
                const values = line.split(";").filter(v => v !== "").map(v => Number(v) / 100);
                if (values.length) root.bars = values;
            }
        }
        onRunningChanged: if (!running) root.bars = [0, 0, 0, 0, 0, 0, 0, 0];
    }

    onActiveChanged: if (!root.active) root.bars = [0, 0, 0, 0, 0, 0, 0, 0];
}
