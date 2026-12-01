import QtQuick
import QtQuick.Layouts
import "../theme"
import "../components"
import "../services"

Item {
    id: root

    ColumnLayout {
        anchors.fill: parent
        spacing: 4

        MetricRow {
            Layout.fillWidth: true
            Layout.fillHeight: true
            label: "cpu"
            value: Math.round(SysStats.cpu * 100) + "%"
            values: SysStats.cpuHistory
        }
        MetricRow {
            Layout.fillWidth: true
            Layout.fillHeight: true
            label: "memory"
            value: Math.round(SysStats.mem * 100) + "%"
            values: SysStats.memHistory
        }
        MetricRow {
            Layout.fillWidth: true
            Layout.fillHeight: true
            label: "temp"
            value: SysStats.cpuTemp > 0 ? Math.round(SysStats.cpuTemp) + "°" : "—"
            values: SysStats.cpuHistory.map(v => Math.min(1, v))
        }
        MetricRow {
            Layout.fillWidth: true
            Layout.fillHeight: true
            label: "disk"
            value: SysStats.disks.length ? Math.round(SysStats.disks[0].used * 100) + "%" : "—"
            values: [SysStats.disks.length ? SysStats.disks[0].used : 0]
        }
    }

    component MetricRow: ColumnLayout {
        id: row
        property string label
        property string value
        property var values: []

        Layout.fillWidth: true
        Layout.fillHeight: true
        spacing: 1

        RowLayout {
            Layout.fillWidth: true
            Lb { text: row.label; px: 9 }
            Item { Layout.fillWidth: true }
            Lb { text: row.value; color: MaterialTheme.primary; px: 9 }
        }

        Sparkline {
            Layout.fillWidth: true
            Layout.fillHeight: true
            values: row.values
            lineColor: MaterialTheme.primary
            fill: true
        }
    }
}
