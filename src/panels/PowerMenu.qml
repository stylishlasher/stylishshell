import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import "../theme"
import "../components"
import "../services"

// Меню питания: lock, logout, suspend, reboot, power off.
PanelWindow {
    id: root

    required property var screenData
    property var layout: null

    readonly property real s: root.layout ? root.layout.scale : 1
    readonly property int f: root.layout ? root.layout.f : 0
    readonly property int barH: root.layout ? root.layout.barHeight : 40
    readonly property int sideInset: (ShellState.sidebarOpen && ShellState.sidebarSide === "right" && root.layout) ? root.layout.sidebarWidth : 0
    readonly property bool open: ShellState.powerMenuOpen

    property string confirmAction: ""
    property real progress: root.open ? 1 : 0
    Behavior on progress { NumberAnimation { duration: Motion.duration(Motion.fast); easing.type: Easing.BezierSpline; easing.bezierCurve: Motion.emphasizedDecelerate } }

    function px(value) { return Math.round(value * root.s); }

    function run(action) {
        if (action === "reboot" || action === "poweroff") {
            if (root.confirmAction !== action) {
                root.confirmAction = action;
                confirmTimer.restart();
                return;
            }
        }
        root.confirmAction = "";
        confirmTimer.stop();
        ShellState.setPowerMenu(false);
        switch (action) {
        case "lock":
            Lock.lock();
            break;
        case "logout":
            Quickshell.execDetached(["bash", "-c", 'loginctl terminate-session "$XDG_SESSION_ID"']);
            break;
        case "suspend":
            Quickshell.execDetached(["systemctl", "suspend"]);
            break;
        case "reboot":
            Quickshell.execDetached(["systemctl", "reboot"]);
            break;
        case "poweroff":
            Quickshell.execDetached(["systemctl", "poweroff"]);
            break;
        }
    }

    screen: root.screenData
    anchors { top: true; right: true }
    margins.top: root.f + root.barH
    margins.right: root.f + root.sideInset
    implicitWidth: root.px(250)
    implicitHeight: root.px(5 * 42 + 40)
    color: "transparent"
    visible: root.open || root.progress > 0.001
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "stylishshell-power"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    IpcHandler {
        target: "power"
        function toggle(): void { ShellState.togglePowerMenu(); }
        function open(): void { ShellState.setPowerMenu(true); }
        function close(): void { ShellState.setPowerMenu(false); }
    }

    Timer {
        id: confirmTimer
        interval: 3200
        onTriggered: root.confirmAction = ""
    }

    Rectangle {
        anchors.fill: parent
        topLeftRadius: 0
        topRightRadius: 0
        bottomLeftRadius: Tokens.radius18
        bottomRightRadius: Tokens.radius18
        color: MaterialTheme.surfaceContainer
        border.width: 1
        border.color: MaterialTheme.outlineVariant
        clip: true
        opacity: root.progress
        y: (1 - root.progress) * -height

        Column {
            anchors.fill: parent
            anchors.margins: root.px(8)
            spacing: root.px(2)

            Lb {
                text: "power"
                color: MaterialTheme.primary
                px: root.px(9)
                leftPadding: root.px(8)
                topPadding: root.px(5)
                bottomPadding: root.px(7)
            }

            ActionRow { glyph: "lock"; label: "Lock"; onActivated: root.run("lock") }
            ActionRow { glyph: "logout"; label: "Log out"; onActivated: root.run("logout") }
            ActionRow { glyph: "bedtime"; label: "Suspend"; onActivated: root.run("suspend") }
            ActionRow {
                glyph: "restart_alt"
                label: root.confirmAction === "reboot" ? "confirm restart" : "Restart"
                danger: root.confirmAction === "reboot"
                onActivated: root.run("reboot")
            }
            ActionRow {
                glyph: "power_settings_new"
                label: root.confirmAction === "poweroff" ? "confirm power off" : "Power off"
                danger: root.confirmAction === "poweroff"
                onActivated: root.run("poweroff")
            }
        }
    }

    component ActionRow: Rectangle {
        id: row
        property string glyph: ""
        property string label: ""
        property bool danger: false
        signal activated()

        width: parent.width
        height: root.px(38)
        radius: Tokens.radius12
        color: rowHover.hovered ? (row.danger ? MaterialTheme.errorContainer : MaterialTheme.surfaceContainerHigh) : "transparent"
        Behavior on color { ColorAnimation { duration: Motion.duration(Motion.fast) } }

        Row {
            anchors.fill: parent
            anchors.leftMargin: root.px(10)
            anchors.rightMargin: root.px(10)
            spacing: root.px(10)
            Symbol {
                anchors.verticalCenter: parent.verticalCenter
                text: row.glyph
                px: root.px(17)
                color: row.danger ? MaterialTheme.error : MaterialTheme.surfaceVariantInk
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: row.label
                font.family: Tokens.fontUi
                font.pixelSize: root.px(12)
                font.weight: Font.Medium
                color: row.danger ? MaterialTheme.errorContainerInk : MaterialTheme.surfaceInk
            }
        }

        HoverHandler { id: rowHover; cursorShape: Qt.PointingHandCursor }
        TapHandler { onTapped: row.activated() }
    }
}
