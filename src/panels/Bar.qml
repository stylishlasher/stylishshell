import QtQuick
import Qt5Compat.GraphicalEffects
import Quickshell
import Quickshell.Services.UPower
import Quickshell.Wayland
import "../theme"
import "../components"
import "../services"
import "../compositor"

// Бар SIGNAL: full-width, примыкает к внутреннему краю Frame, radius 0.
// Слева — знак/сайдбар и воркспейсы, в центре — часы, справа — статус.
PanelWindow {
    id: root

    required property var screenData
    property var layout: null

    readonly property real s: root.layout ? root.layout.scale : 1
    readonly property int f: root.layout ? root.layout.f : 0
    readonly property bool island: ShellState.barMode === "island"
    readonly property int barH: root.layout ? (root.island ? root.layout.islandHeight : root.layout.barHeight) : 56
    readonly property bool sidebarRight: ShellState.sidebarOpen && ShellState.sidebarSide === "right"
    readonly property bool sidebarLeft: ShellState.sidebarOpen && !root.sidebarRight
    readonly property int leftInset: (root.sidebarLeft && root.layout) ? root.layout.sidebarWidth : 0
    readonly property int rightInset: (root.sidebarRight && root.layout) ? root.layout.sidebarWidth : 0
    readonly property int screenW: root.layout ? root.layout.screenWidth : 1920
    readonly property int islandWidth: root.px(360)
    readonly property int leftMargin: root.island
        ? root.f + root.leftInset + Math.max(0, Math.round(((root.layout ? root.layout.innerWidth : 1920) - root.leftInset - root.rightInset - root.islandWidth) / 2))
        : root.f
    readonly property int rightMargin: root.island
        ? Math.max(root.f, root.screenW - root.leftMargin - root.islandWidth)
        : root.f + root.rightInset
    property real reveal: 0

    NumberAnimation on reveal {
        from: 0
        to: 1
        duration: Motion.duration(Motion.slow)
        easing.type: Easing.BezierSpline
        easing.bezierCurve: Motion.emphasizedDecelerate
    }

    screen: root.screenData
    anchors {
        top: true
        left: true
        right: true
    }
    margins {
        top: root.island ? root.f + root.px(4) : root.f
        left: root.leftMargin
        right: root.rightMargin
    }
    implicitHeight: root.barH
    color: "transparent"
    // Окна живут ниже бара, а не под ним; island тоже резервирует свою полосу.
    exclusiveZone: root.f + (root.island ? root.px(4) : 0) + root.barH
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.namespace: "stylishshell-bar"

    function px(v) { return Math.round(v * root.s); }

    SystemClock { id: clock; precision: SystemClock.Minutes }

    WheelHandler {
        onWheel: (event) => {
            const delta = event.angleDelta.y;
            if (delta === 0) return;
            Compositor.focusWorkspaceStep(delta < 0 ? 1 : -1);
            event.accepted = true;
        }
    }

    Rectangle {
        id: barSurface
        anchors.fill: parent
        radius: root.island ? height / 2 : 0
        clip: root.island
        color: MaterialTheme.surfaceContainerLow
        transform: Translate { y: (1 - root.reveal) * -root.barH }

        // Pulse line внутри закруглённой поверхности, чтобы не торчала за углами.
        PulseLine {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            height: root.px(2)
            bars: Cava.bars
            phase: root.pulsePhase
            amplitude: root.px(1.5)
            lineWidth: root.px(1.2)
            lineColor: MaterialTheme.primary
            opacity: Media.playing ? 0.9 : 0.35
        }

        FestiveGarland {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            height: root.px(5)
            visible: Festive.enabled && Festive.decorations
            bulbSize: root.px(1.8)
        }
    }

    Item {
        id: content
        x: root.island ? root.px(14) : root.px(16) + root.leftInset
        y: 0
        width: parent.width - (root.island ? root.px(28) : root.px(32) + root.leftInset)
        height: parent.height
        transform: Translate { y: (1 - root.reveal) * -root.barH }

        Behavior on x {
            NumberAnimation {
                duration: Motion.duration(Motion.normal)
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Motion.emphasizedDecelerate
            }
        }

        // ---- left: sign + workspaces ----
        Row {
            id: left
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            spacing: root.px(14)

            Item {
                id: mark
                visible: ShellState.barLauncher
                width: root.px(30)
                height: root.px(30)
                anchors.verticalCenter: parent.verticalCenter

                Image {
                    anchors.fill: parent
                    anchors.margins: root.px(4)
                    source: Distro.loaded ? Quickshell.iconPath(Distro.iconName, "application-x-executable") : ""
                    sourceSize.width: root.px(22) * 2
                    sourceSize.height: root.px(22) * 2
                    fillMode: Image.PreserveAspectFit
                    asynchronous: true
                    layer.enabled: true
                    layer.effect: ColorOverlay { color: MaterialTheme.primary }
                }

                StateLayer {
                    anchors.fill: parent
                    radius: width / 2
                    hovered: markHover.hovered
                }

                HoverHandler {
                    id: markHover
                    cursorShape: Qt.PointingHandCursor
                }
                TapHandler { onTapped: ShellState.toggleLauncher() }
            }

            Row {
                anchors.verticalCenter: parent.verticalCenter
                spacing: root.px(8)
                visible: !root.island && ShellState.barWorkspaces

                Repeater {
                    model: 9

                    Item {
                        required property int index
                        readonly property int wsId: index + 1
                        readonly property var ws: {
                            const list = Compositor.workspaces;
                            for (let i = 0; i < list.length; i++) {
                                if (Number(list[i].id) === wsId) return list[i];
                            }
                            return null;
                        }
                        readonly property bool focused: Compositor.activeWorkspace
                            ? Number(Compositor.activeWorkspace.id) === wsId : false
                        readonly property bool occupied: ws && ws.windows ? ws.windows.length > 0 : false

                        width: root.px(focused ? 28 : 10)
                        height: root.px(18)

                        Rectangle {
                            anchors.centerIn: parent
                            width: parent.width
                            height: root.px(8)
                            radius: height / 2
                            color: parent.focused
                                ? MaterialTheme.primary
                                : parent.occupied ? MaterialTheme.surfaceVariantInk : MaterialTheme.outlineVariant
                            opacity: parent.focused ? 1 : (parent.occupied ? 0.65 : 0.4)
                            Behavior on width { NumberAnimation { duration: Motion.duration(Motion.fast) } }
                            Behavior on color { ColorAnimation { duration: Motion.duration(Motion.fast) } }
                        }

                        HoverHandler { cursorShape: Qt.PointingHandCursor }
                        TapHandler { onTapped: Compositor.focusWorkspace(parent.wsId) }
                    }
                }
            }
        }

        // ---- centre: clock + date ----
        Row {
            id: centre
            anchors.centerIn: parent
            spacing: root.px(12)

            HoverHandler { cursorShape: Qt.PointingHandCursor }
            TapHandler { onTapped: ShellState.toggleDashboard() }

            Num {
                text: Qt.formatTime(clock.date, "HH:mm")
                font.pixelSize: root.px(root.island ? 20 : 28)
                color: MaterialTheme.surfaceInk
            }

            Column {
                anchors.verticalCenter: parent.verticalCenter
                spacing: root.px(1)
                visible: !root.island
                Lb {
                    text: Qt.locale("en_US").toString(clock.date, "ddd").toUpperCase()
                    color: MaterialTheme.surfaceVariantInk
                    px: root.px(10)
                }
                Lb {
                    text: Qt.locale("en_US").toString(clock.date, "d MMM").toUpperCase()
                    color: MaterialTheme.surfaceVariantInk
                    px: root.px(10)
                }
            }
        }

        // ---- active window ----
        Column {
            anchors.left: left.right
            anchors.right: centre.left
            anchors.leftMargin: root.px(28)
            anchors.rightMargin: root.px(28)
            anchors.verticalCenter: parent.verticalCenter
            spacing: root.px(2)
            visible: !root.island

            Text {
                width: parent.width
                text: Compositor.activeWindow ? Compositor.activeWindow.title : "SIGNAL · desktop"
                textFormat: Text.PlainText
                elide: Text.ElideRight
                font.family: Tokens.fontUi
                font.pixelSize: root.px(14)
                font.weight: Font.Medium
                color: Compositor.activeWindow ? MaterialTheme.surfaceInk : MaterialTheme.surfaceVariantInk
            }

            Lb {
                width: parent.width
                elide: Text.ElideRight
                text: Compositor.activeWindow
                    ? ((Compositor.activeWindow.class || Compositor.activeWindow.appId) + " · ws " + Compositor.activeWindow.workspace)
                    : "desktop"
                px: root.px(10)
            }
        }

        // ---- right: status ----
        Row {
            id: right
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: root.px(4)

            BarSymbol {
                visible: !root.island && ShellState.barSettings
                symbol: "settings"
                onClicked: ShellState.toggleSettings()
            }

            BarSymbol {
                visible: !root.island && ShellState.barWifi
                symbol: Connectivity.wifiEnabled ? "wifi" : "wifi_off"
                on: Connectivity.wifiEnabled || ShellState.popup === "wifi"
                onClicked: ShellState.togglePopup("wifi")
            }

            BarSymbol {
                visible: !root.island && ShellState.barBluetooth
                symbol: Connectivity.bluetoothEnabled ? "bluetooth" : "bluetooth_disabled"
                on: Connectivity.bluetoothEnabled || ShellState.popup === "bluetooth"
                onClicked: ShellState.togglePopup("bluetooth")
            }

            BarSymbol {
                visible: !root.island && ShellState.barOverlay
                symbol: "widgets"
                on: ShellState.gameOpen
                onClicked: ShellState.gameOpen = !ShellState.gameOpen
            }

            BarSymbol {
                visible: ShellState.barGameMode
                symbol: "speed"
                on: GameMode.enabled
                onClicked: GameMode.toggle()
            }

            BarSymbol {
                visible: !root.island && ShellState.barNightLight
                symbol: NightLight.enabled ? "bedtime" : "wb_sunny"
                on: NightLight.enabled
                onClicked: NightLight.toggle()
            }

            BarSymbol {
                visible: ShellState.barVolume
                symbol: Audio.muted ? "volume_off" : "volume_up"
                on: (!Audio.muted && Audio.available) || ShellState.popup === "volume"
                onClicked: ShellState.togglePopup("volume")
            }

            BarSymbol {
                visible: ShellState.barNotifications
                symbol: Notifications.dnd ? "notifications_off" : "notifications"
                on: Notifications.count > 0
                filled: Notifications.count > 0
                badge: Notifications.count > 0 ? Notifications.count : 0
                onClicked: ShellState.setSidebar(true)
            }

            BatteryChip { scale: root.s; visible: ShellState.barBattery }

            BarSymbol {
                visible: ShellState.barPower
                symbol: "power_settings_new"
                onClicked: ShellState.togglePowerMenu()
            }


        }
    }

    // ---- pulse line: нижний край бара ----
    property real pulsePhase: 0
    NumberAnimation on pulsePhase {
        from: 0
        to: 1
        duration: 2400
        loops: Animation.Infinite
        running: Media.playing
    }

    // ---- inline components ----

    component BarSymbol: Item {
        id: bs
        property string symbol: ""
        property bool on: false
        property bool filled: false
        property int badge: 0
        signal clicked()

        width: root.px(30)
        height: root.px(30)

        StateLayer {
            anchors.fill: parent
            radius: root.px(8)
            hovered: bsHover.hovered
            pressed: bsTap.pressed
        }

        Symbol {
            anchors.centerIn: parent
            text: bs.symbol
            px: root.px(17)
            filled: bs.filled || bs.on
            color: bs.on ? MaterialTheme.primary : MaterialTheme.surfaceVariantInk
            Behavior on color { ColorAnimation { duration: Motion.duration(Motion.fast) } }
        }

        Rectangle {
            visible: bs.badge > 0
            anchors.right: parent.right
            anchors.top: parent.top
            width: root.px(14)
            height: root.px(14)
            radius: width / 2
            color: MaterialTheme.error
            Text {
                anchors.centerIn: parent
                text: bs.badge > 9 ? "9+" : bs.badge
                font.family: Tokens.fontMono
                font.pixelSize: root.px(8)
                color: MaterialTheme.errorInk
            }
        }

        HoverHandler { id: bsHover; cursorShape: Qt.PointingHandCursor }
        TapHandler { id: bsTap; onTapped: bs.clicked() }
    }

    component BatteryChip: Item {
        id: bat
        property real scale: 1
        readonly property var dev: UPower.displayDevice
        readonly property int pct: bat.dev ? Math.round(bat.dev.percentage * 100) : 0
        readonly property bool charging: bat.dev && bat.dev.state === UPowerDeviceState.Charging
        readonly property bool low: !bat.charging && UPower.onBattery && bat.pct <= 15

        width: root.px(58)
        height: root.px(30)

        Row {
            anchors.centerIn: parent
            spacing: root.px(5)
            Symbol {
                anchors.verticalCenter: parent.verticalCenter
                text: bat.charging ? "bolt" : "battery_android_full"
                px: root.px(16)
                color: bat.low ? MaterialTheme.error : MaterialTheme.surfaceVariantInk
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: bat.dev ? bat.pct + "%" : "—"
                font.family: Tokens.fontMono
                font.pixelSize: root.px(11)
                color: bat.low ? MaterialTheme.error : MaterialTheme.surfaceInk
            }
        }
    }
}
