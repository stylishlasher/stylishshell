import QtQuick
import "../theme"
import "../components"
import "../services"

// Ресурсы как в end-4: вкладки CPU / RAM / Swap, крупный процент, график.
Item {
    id: root

    property int tab: 0
    property var swapHistory: []

    readonly property var current: {
        if (root.tab === 0) return { value: SysStats.cpu, history: SysStats.cpuHistory, detail: "of 100%" };
        if (root.tab === 1) return { value: SysStats.mem, history: SysStats.memHistory, detail: root.gb(SysStats.memUsed) + " / " + root.gb(SysStats.memTotal) };
        return { value: SysStats.swap, history: root.swapHistory, detail: root.gb(SysStats.swapUsed) };
    }

    function gb(bytes) {
        const value = Number(bytes || 0) / (1024 * 1024);
        return value >= 1024 ? (value / 1024).toFixed(1) + " GB" : Math.round(value) + " MB";
    }

    onVisibleChanged: if (visible) SysStats.gameActive = true

    Timer {
        running: root.visible
        interval: 2000
        repeat: true
        onTriggered: {
            const next = root.swapHistory.concat([SysStats.swap]);
            root.swapHistory = next.slice(-60);
        }
    }

    Column {
        anchors.fill: parent
        anchors.margins: 12
        spacing: 10

        Row {
            id: tabsRow
            width: parent.width
            height: 28
            spacing: 6
            Repeater {
                model: ["cpu", "ram", "swap"]
                Rectangle {
                    required property int index
                    required property string modelData
                    width: tabLabel.implicitWidth + 22
                    height: 28
                    radius: height / 2
                    color: root.tab === index ? MaterialTheme.primaryContainer
                        : tabHover.hovered ? MaterialTheme.surfaceContainerHighest : MaterialTheme.surfaceContainerHigh
                    border.width: 1
                    border.color: root.tab === index ? MaterialTheme.primary : MaterialTheme.outlineVariant
                    Lb {
                        id: tabLabel
                        anchors.centerIn: parent
                        text: modelData
                        px: 8
                        color: root.tab === index ? MaterialTheme.primaryContainerInk : MaterialTheme.surfaceVariantInk
                    }
                    HoverHandler { id: tabHover; cursorShape: Qt.PointingHandCursor }
                    TapHandler { onTapped: root.tab = index }
                }
            }
        }

        Row {
            width: parent.width
            height: Math.max(60, parent.height - tabsRow.height - 10)
            spacing: 14

            Column {
                width: 130
                anchors.verticalCenter: parent.verticalCenter
                spacing: 2
                Num {
                    text: Math.round(root.current.value * 100) + "%"
                    font.pixelSize: 40
                    color: MaterialTheme.surfaceInk
                }
                Lb {
                    width: parent.width
                    text: root.current.detail
                    px: 8
                    color: MaterialTheme.surfaceVariantInk
                    elide: Text.ElideRight
                }
                Item { width: 1; height: 4 }
                Lb {
                    width: parent.width
                    text: SysStats.cpuTemp > 0 ? Math.round(SysStats.cpuTemp) + "°C · " + SysStats.iface : "—"
                    px: 8
                    color: MaterialTheme.primary
                    elide: Text.ElideRight
                }
            }

            Rectangle {
                width: parent.width - 144
                height: parent.height
                radius: Tokens.radius12
                color: MaterialTheme.surfaceContainerLow
                clip: true

                Sparkline {
                    anchors.fill: parent
                    anchors.margins: 8
                    values: root.current.history && root.current.history.length ? root.current.history : [0, 0]
                    lineColor: MaterialTheme.primary
                    lineWidth: 1.6
                    fill: true
                }
            }
        }
    }
}
