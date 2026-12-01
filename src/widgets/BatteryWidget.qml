import QtQuick
import Quickshell.Services.UPower
import "../theme"
import "../components"

Item {
    id: root
    anchors.fill: parent

    readonly property var dev: UPower.displayDevice
    readonly property int pct: root.dev ? Math.round(root.dev.percentage * 100) : 0
    readonly property bool charging: root.dev && root.dev.state === UPowerDeviceState.Charging
    readonly property string remaining: {
        if (!root.dev) return "";
        const sec = root.charging ? root.dev.timeToFull : root.dev.timeToEmpty;
        if (!sec || sec <= 0) return root.charging ? "on ac" : "estimating";
        const m = Math.round(sec / 60);
        return m >= 60 ? Math.floor(m / 60) + " h " + (m % 60) + " m" : m + " m";
    }

    Column {
        anchors.fill: parent
        spacing: 6

        Row {
            width: parent.width
            Lb { text: root.charging ? "charging" : "battery"; color: MaterialTheme.primary; px: 9 }
            Item { width: Math.max(0, parent.width - 120); height: 1 }
            Lb { text: root.charging ? "ac" : "on battery"; px: 9 }
        }

        Row {
            width: parent.width
            spacing: 10
            Icon {
                anchors.verticalCenter: parent.verticalCenter
                text: root.charging ? "\u{F0084}" : (root.pct <= 15 ? "\u{F0083}" : "\u{F0079}")
                px: 28
                color: root.pct <= 15 && !root.charging ? MaterialTheme.error : MaterialTheme.primary
            }
            Num { anchors.verticalCenter: parent.verticalCenter; text: root.dev ? root.pct + "%" : "—"; font.pixelSize: 42 }
        }

        Seg {
            width: parent.width
            height: 5
            n: 24
            f: root.pct / 100
            inkFor: root.pct <= 15 && !root.charging ? MaterialTheme.error : MaterialTheme.primary
        }

        Lb {
            width: parent.width
            text: root.remaining + (root.charging ? " · charging" : " left")
            color: MaterialTheme.surfaceVariantInk
            px: 9
        }
    }
}
