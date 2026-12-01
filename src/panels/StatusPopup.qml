import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Networking
import "../theme"
import "../components"
import "../services"

// Кастомные поповеры статуса: Wi-Fi, Bluetooth, громкость.
PanelWindow {
    id: root

    required property var screenData
    property var layout: null

    readonly property real s: root.layout ? root.layout.scale : 1
    readonly property int f: root.layout ? root.layout.f : 0
    readonly property int barH: root.layout ? root.layout.barHeight : 40
    readonly property int sideInset: (ShellState.sidebarOpen && ShellState.sidebarSide === "right" && root.layout) ? root.layout.sidebarWidth : 0
    readonly property string mode: ShellState.popup
    readonly property bool open: root.mode !== ""

    property var pskTarget: null
    property string pskError: ""

    property real progress: root.open ? 1 : 0
    Behavior on progress { NumberAnimation { duration: Motion.duration(Motion.fast); easing.type: Easing.BezierSpline; easing.bezierCurve: Motion.emphasizedDecelerate } }

    function px(value) { return Math.round(value * root.s); }

    function activateNetwork(network) {
        root.pskError = "";
        if (!network) return;
        if (network.connected) {
            Connectivity.disconnect(network);
            return;
        }
        if (!Connectivity.isSecured(network) || network.known) {
            Connectivity.connect(network);
            return;
        }
        root.pskTarget = network;
        Qt.callLater(function() { if (pskField) pskField.forceActiveFocus(); });
    }

    function submitPsk() {
        if (!root.pskTarget) return;
        if (!pskField.text) {
            root.pskError = "enter the password";
            return;
        }
        Connectivity.connect(root.pskTarget, pskField.text);
        root.pskTarget = null;
    }

    function toggleBtDevice(device) {
        if (!device) return;
        device.connected = !device.connected;
    }

    screen: root.screenData
    anchors { top: true; right: true }
    margins.top: root.f + root.barH
    margins.right: root.f + root.sideInset
    implicitWidth: root.px(360)
    implicitHeight: root.px(root.mode === "volume" ? 390 : 470)
    color: "transparent"
    visible: root.open || root.progress > 0.001
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "stylishshell-status-popup"
    focusable: root.open
    WlrLayershell.keyboardFocus: root.open ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

    IpcHandler {
        target: "status"
        function toggle(name: string): void { ShellState.togglePopup(name); }
        function close(): void { ShellState.closePopup(); }
        function wifi(on: bool): void { Connectivity.setWifi(on); }
        function bluetooth(on: bool): void { if (Connectivity.btAdapter) Connectivity.btAdapter.enabled = on; }
    }

    Connections {
        target: ShellState
        function onPopupChanged() {
            if (!ShellState.popup) {
                root.pskTarget = null;
                root.pskError = "";
                return;
            }
            if (ShellState.popup === "wifi") Connectivity.scan();
        }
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

        Flickable {
            anchors.fill: parent
            anchors.margins: root.px(14)
            contentHeight: content.implicitHeight
            clip: true
            boundsBehavior: Flickable.StopAtBounds

            Column {
                id: content
                width: parent.width
                spacing: root.px(10)

                // ---------- Wi-Fi ----------
                Column {
                    width: parent.width
                    visible: root.mode === "wifi"
                    spacing: root.px(10)

                    Row {
                        width: parent.width
                        spacing: root.px(8)
                        Symbol { anchors.verticalCenter: parent.verticalCenter; text: Connectivity.wifiEnabled ? "wifi" : "wifi_off"; px: root.px(20); color: MaterialTheme.primary }
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: "Wi-Fi"
                            font.family: Tokens.fontUi
                            font.pixelSize: root.px(15)
                            font.weight: Font.DemiBold
                            color: MaterialTheme.surfaceInk
                        }
                        Item { width: Math.max(0, parent.width - root.px(160)); height: 1 }
                        Toggle {
                            anchors.verticalCenter: parent.verticalCenter
                            on: Connectivity.wifiEnabled
                            onToggled: Connectivity.setWifi(!Connectivity.wifiEnabled)
                        }
                    }

                    Row {
                        width: parent.width
                        spacing: root.px(6)
                        Lb {
                            width: parent.width - root.px(44)
                            text: !Connectivity.wifiEnabled ? "radio is off"
                                : Connectivity.wifiConnected ? "connected to " + Connectivity.wifiName
                                : "not connected"
                            color: Connectivity.wifiConnected ? MaterialTheme.primary : MaterialTheme.surfaceVariantInk
                            px: root.px(9)
                            elide: Text.ElideRight
                        }
                        Rectangle {
                            width: root.px(32); height: root.px(28); radius: Tokens.radius6
                            color: scanHover.hovered ? MaterialTheme.surfaceContainerHighest : MaterialTheme.surfaceContainerHigh
                            Behavior on color { ColorAnimation { duration: Motion.duration(Motion.fast) } }
                            Symbol { anchors.centerIn: parent; text: "refresh"; px: root.px(15); color: MaterialTheme.surfaceVariantInk }
                            HoverHandler { id: scanHover; cursorShape: Qt.PointingHandCursor }
                            TapHandler { onTapped: Connectivity.scan() }
                        }
                    }

                    Rectangle { width: parent.width; height: 1; color: MaterialTheme.outlineVariant; opacity: 0.6 }

                    // PSK prompt
                    Column {
                        width: parent.width
                        visible: root.pskTarget !== null
                        spacing: root.px(6)

                        Lb {
                            text: "password for " + (root.pskTarget ? root.pskTarget.name : "")
                            px: root.px(8)
                            color: MaterialTheme.primary
                            elide: Text.ElideRight
                            width: parent.width
                        }
                        Rectangle {
                            width: parent.width; height: root.px(34); radius: Tokens.radius6
                            color: MaterialTheme.surfaceContainerHigh
                            border.width: 1
                            border.color: pskField.activeFocus ? MaterialTheme.primary : MaterialTheme.outlineVariant
                            TextInput {
                                id: pskField
                                anchors.fill: parent
                                anchors.margins: root.px(8)
                                verticalAlignment: TextInput.AlignVCenter
                                echoMode: TextInput.Password
                                passwordCharacter: "●"
                                font.family: Tokens.fontMono
                                font.pixelSize: root.px(12)
                                color: MaterialTheme.surfaceInk
                                selectByMouse: true
                                activeFocusOnPress: true
                                onAccepted: root.submitPsk()
                            }
                        }
                        Row {
                            spacing: root.px(6)
                            Rectangle {
                                width: root.px(90); height: root.px(30); radius: Tokens.radius12
                                color: MaterialTheme.primary
                                Text { anchors.centerIn: parent; text: "connect"; font.family: Tokens.fontUi; font.pixelSize: root.px(11); font.weight: Font.Medium; color: MaterialTheme.primaryInk }
                                HoverHandler { cursorShape: Qt.PointingHandCursor }
                                TapHandler { onTapped: root.submitPsk() }
                            }
                            Rectangle {
                                width: root.px(70); height: root.px(30); radius: Tokens.radius12
                                color: MaterialTheme.surfaceContainerHigh
                                Lb { anchors.centerIn: parent; text: "cancel"; px: root.px(8) }
                                HoverHandler { cursorShape: Qt.PointingHandCursor }
                                TapHandler { onTapped: { root.pskTarget = null; root.pskError = ""; } }
                            }
                        }
                        Lb { visible: root.pskError !== ""; text: root.pskError; color: MaterialTheme.error; px: root.px(8) }
                        Rectangle { width: parent.width; height: 1; color: MaterialTheme.outlineVariant; opacity: 0.6 }
                    }

                    Lb {
                        text: "networks · " + Connectivity.wifiList.length
                        px: root.px(8)
                        color: MaterialTheme.surfaceVariantInk
                    }

                    Repeater {
                        model: Connectivity.wifiList

                        Rectangle {
                            id: netRow
                            required property var modelData
                            width: content.width
                            height: root.px(44)
                            radius: Tokens.radius12
                            color: netHover.hovered ? MaterialTheme.surfaceContainerHigh : "transparent"
                            Behavior on color { ColorAnimation { duration: Motion.duration(Motion.fast) } }

                            Row {
                                anchors.fill: parent
                                anchors.leftMargin: root.px(8)
                                anchors.rightMargin: root.px(8)
                                spacing: root.px(8)
                                Symbol {
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: netRow.modelData.connected ? "wifi"
                                        : (netRow.modelData.signalStrength || 0) > 0.55 ? "wifi" : "wifi_2_bar"
                                    px: root.px(17)
                                    color: netRow.modelData.connected ? MaterialTheme.primary : MaterialTheme.surfaceVariantInk
                                }
                                Column {
                                    width: parent.width - root.px(120)
                                    anchors.verticalCenter: parent.verticalCenter
                                    spacing: root.px(1)
                                    Text {
                                        width: parent.width
                                        text: netRow.modelData.name || "hidden"
                                        elide: Text.ElideRight
                                        font.family: Tokens.fontUi
                                        font.pixelSize: root.px(12)
                                        font.weight: Font.Medium
                                        color: MaterialTheme.surfaceInk
                                    }
                                    Lb {
                                        text: netRow.modelData.connected ? "connected"
                                            : netRow.modelData.known ? "saved"
                                            : (Connectivity.isSecured(netRow.modelData) ? "secured" : "open")
                                        px: root.px(8)
                                        color: netRow.modelData.connected ? MaterialTheme.primary : MaterialTheme.surfaceVariantInk
                                    }
                                }
                                Item { width: 1; height: 1 }
                                Symbol {
                                    visible: Connectivity.isSecured(netRow.modelData)
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: netRow.modelData.known ? "lock" : "lock_open"
                                    px: root.px(14)
                                    color: MaterialTheme.surfaceVariantInk
                                }
                                Symbol {
                                    visible: netRow.modelData.connected
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: "check_circle"
                                    px: root.px(16)
                                    color: MaterialTheme.primary
                                }
                            }

                            HoverHandler { id: netHover; cursorShape: Qt.PointingHandCursor }
                            TapHandler { onTapped: root.activateNetwork(netRow.modelData) }
                        }
                    }

                    Lb {
                        visible: Connectivity.wifiEnabled && Connectivity.wifiList.length === 0
                        text: "scanning…"
                        px: root.px(8)
                    }
                }

                // ---------- Bluetooth ----------
                Column {
                    width: parent.width
                    visible: root.mode === "bluetooth"
                    spacing: root.px(10)

                    Row {
                        width: parent.width
                        spacing: root.px(8)
                        Symbol { anchors.verticalCenter: parent.verticalCenter; text: "bluetooth"; px: root.px(20); color: MaterialTheme.primary }
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: "Bluetooth"
                            font.family: Tokens.fontUi
                            font.pixelSize: root.px(15)
                            font.weight: Font.DemiBold
                            color: MaterialTheme.surfaceInk
                        }
                        Item { width: Math.max(0, parent.width - root.px(180)); height: 1 }
                        Toggle {
                            anchors.verticalCenter: parent.verticalCenter
                            on: Connectivity.bluetoothEnabled
                            onToggled: Connectivity.toggleBt()
                        }
                    }

                    Row {
                        width: parent.width
                        Lb {
                            width: parent.width - root.px(120)
                            text: !Connectivity.bluetoothEnabled ? "adapter is off"
                                : Connectivity.btConnected ? "connected to " + (Connectivity.btConnected.name || "device")
                                : "not connected"
                            color: Connectivity.btConnected ? MaterialTheme.primary : MaterialTheme.surfaceVariantInk
                            px: root.px(9)
                            elide: Text.ElideRight
                        }
                        Rectangle {
                            width: root.px(96); height: root.px(28); radius: Tokens.radius6
                            color: btScanHover.hovered ? MaterialTheme.surfaceContainerHighest : MaterialTheme.surfaceContainerHigh
                            Behavior on color { ColorAnimation { duration: Motion.duration(Motion.fast) } }
                            Lb {
                                anchors.centerIn: parent
                                text: Connectivity.btAdapter && Connectivity.btAdapter.discovering ? "stop scan" : "scan"
                                px: root.px(8)
                                color: MaterialTheme.surfaceVariantInk
                            }
                            HoverHandler { id: btScanHover; cursorShape: Qt.PointingHandCursor }
                            TapHandler { onTapped: if (Connectivity.btAdapter) Connectivity.btAdapter.discovering = !Connectivity.btAdapter.discovering }
                        }
                    }

                    Rectangle { width: parent.width; height: 1; color: MaterialTheme.outlineVariant; opacity: 0.6 }

                    Lb { text: "devices · " + Connectivity.btList.length; px: root.px(8) }

                    Repeater {
                        model: Connectivity.btList

                        Rectangle {
                            id: btRow
                            required property var modelData
                            width: content.width
                            height: root.px(44)
                            radius: Tokens.radius12
                            color: btHover.hovered ? MaterialTheme.surfaceContainerHigh : "transparent"
                            Behavior on color { ColorAnimation { duration: Motion.duration(Motion.fast) } }

                            Row {
                                anchors.fill: parent
                                anchors.leftMargin: root.px(8)
                                anchors.rightMargin: root.px(8)
                                spacing: root.px(8)
                                Symbol {
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: btRow.modelData.connected ? "bluetooth_connected" : "bluetooth"
                                    px: root.px(17)
                                    color: btRow.modelData.connected ? MaterialTheme.primary : MaterialTheme.surfaceVariantInk
                                }
                                Column {
                                    width: parent.width - root.px(90)
                                    anchors.verticalCenter: parent.verticalCenter
                                    spacing: root.px(1)
                                    Text {
                                        width: parent.width
                                        text: btRow.modelData.name || btRow.modelData.address || "device"
                                        elide: Text.ElideRight
                                        font.family: Tokens.fontUi
                                        font.pixelSize: root.px(12)
                                        font.weight: Font.Medium
                                        color: MaterialTheme.surfaceInk
                                    }
                                    Lb {
                                        text: btRow.modelData.connected ? "connected" : btRow.modelData.paired ? "paired" : "available"
                                        px: root.px(8)
                                        color: btRow.modelData.connected ? MaterialTheme.primary : MaterialTheme.surfaceVariantInk
                                    }
                                }
                                Item { width: 1; height: 1 }
                                Symbol {
                                    visible: btRow.modelData.connected
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: "check_circle"
                                    px: root.px(16)
                                    color: MaterialTheme.primary
                                }
                            }

                            HoverHandler { id: btHover; cursorShape: Qt.PointingHandCursor }
                            TapHandler { onTapped: root.toggleBtDevice(btRow.modelData) }
                        }
                    }

                    Lb {
                        visible: Connectivity.bluetoothEnabled && Connectivity.btList.length === 0
                        text: "no devices"
                        px: root.px(8)
                    }
                }

                // ---------- Volume ----------
                Column {
                    width: parent.width
                    visible: root.mode === "volume"
                    spacing: root.px(12)

                    Row {
                        width: parent.width
                        spacing: root.px(8)
                        Symbol { anchors.verticalCenter: parent.verticalCenter; text: Audio.muted ? "volume_off" : "volume_up"; px: root.px(20); color: MaterialTheme.primary }
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: "Output"
                            font.family: Tokens.fontUi
                            font.pixelSize: root.px(15)
                            font.weight: Font.DemiBold
                            color: MaterialTheme.surfaceInk
                        }
                        Item { width: Math.max(0, parent.width - root.px(200)); height: 1 }
                        Lb { anchors.verticalCenter: parent.verticalCenter; text: Math.round(Audio.volume * 100) + "%"; px: root.px(9); color: MaterialTheme.surfaceInk }
                    }

                    Rectangle {
                        id: volTrack
                        width: parent.width
                        height: 6
                        radius: 3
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
                        spacing: root.px(6)
                        Rectangle {
                            width: root.px(70); height: root.px(28); radius: height / 2
                            color: Audio.muted ? MaterialTheme.secondaryContainer : MaterialTheme.surfaceContainerHigh
                            Row {
                                anchors.centerIn: parent
                                spacing: root.px(4)
                                Symbol { anchors.verticalCenter: parent.verticalCenter; text: Audio.muted ? "volume_off" : "volume_mute"; px: root.px(13); color: Audio.muted ? MaterialTheme.secondaryContainerInk : MaterialTheme.surfaceVariantInk }
                                Lb { anchors.verticalCenter: parent.verticalCenter; text: "mute"; px: root.px(8) }
                            }
                            HoverHandler { cursorShape: Qt.PointingHandCursor }
                            TapHandler { onTapped: Audio.toggleMute() }
                        }
                        Lb { anchors.verticalCenter: parent.verticalCenter; text: Audio.streams.length + " apps"; px: root.px(8) }
                    }

                    Rectangle { width: parent.width; height: 1; color: MaterialTheme.outlineVariant; opacity: 0.6 }

                    Repeater {
                        model: Audio.streams
                        VolumeRow { required property var modelData; node: modelData; width: content.width }
                    }

                    Text {
                        visible: Audio.streams.length === 0
                        text: "no application streams"
                        font.family: Tokens.fontUi
                        font.pixelSize: root.px(11)
                        color: MaterialTheme.surfaceVariantInk
                    }
                }
            }
        }
    }

    component Toggle: Rectangle {
        id: sw
        property bool on: false
        signal toggled()
        width: root.px(46); height: root.px(26); radius: height / 2
        color: sw.on ? MaterialTheme.primary : MaterialTheme.surfaceContainerHighest
        border.width: 1
        border.color: sw.on ? MaterialTheme.primary : MaterialTheme.outlineVariant

        Rectangle {
            width: root.px(18); height: width; radius: width / 2
            y: (sw.height - height) / 2
            x: sw.on ? sw.width - width - root.px(4) : root.px(4)
            color: sw.on ? MaterialTheme.primaryInk : MaterialTheme.surfaceVariantInk
            Behavior on x { NumberAnimation { duration: Motion.duration(Motion.fast); easing.type: Easing.BezierSpline; easing.bezierCurve: Motion.emphasizedDecelerate } }
        }
        HoverHandler { cursorShape: Qt.PointingHandCursor }
        TapHandler { onTapped: sw.toggled() }
    }
}
