import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Notifications
import "../theme"
import "../components"
import "../services"

// Сайдбар: full-height монолит, влит в левый край. Внутри — только важное:
// WARP/Wi-Fi/Bluetooth/DND/Game Mode, звук/яркость, медиа, уведомления, календарь.
PanelWindow {
    id: root

    required property var screenData
    property var layout: null

    readonly property real s: root.layout ? root.layout.scale : 1
    readonly property int f: root.layout ? root.layout.f : 0
    readonly property int w: root.layout ? root.layout.sidebarWidth : 420
    readonly property int barH: root.layout ? root.layout.barHeight : 56
    readonly property int innerH: root.layout ? root.layout.innerHeight : 1080
    readonly property int innerW: root.layout ? root.layout.innerWidth : 1920
    property real calendarReserve: 0

    property real progress: ShellState.sidebarOpen ? 1 : 0
    Behavior on progress {
        NumberAnimation {
            duration: Motion.duration(Motion.normal)
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Motion.emphasizedDecelerate
        }
    }

    screen: root.screenData
    readonly property bool onRight: ShellState.sidebarSide === "right"
    anchors {
        left: !root.onRight
        right: root.onRight
        top: true
        bottom: true
    }
    implicitWidth: root.w + root.f
    // Бар с exclusiveZone сдвигает layer-поверхности вниз; компенсируем,
    // чтобы верхняя граница сайдбара начиналась от y=0 и сливалась с баром.
    margins.top: -(root.barH + root.f * 2)
    color: "transparent"
    visible: ShellState.sidebarOpen || root.progress > 0.001
    // Сайдбар — часть рабочей области: окна сдвигаются вправо, а не уходят под панель.
    exclusiveZone: ShellState.sidebarOpen ? root.w + root.f : 0
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "stylishshell-sidebar"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    mask: Region {
        x: 0
        y: 0
        width: root.w + root.f
        height: root.innerH + root.f * 2
    }

    function px(v) { return Math.round(v * root.s); }

    Binding {
        target: Warp
        property: "active"
        value: root.visible
    }

    SystemClock { id: clock; precision: SystemClock.Minutes }

    IpcHandler {
        target: "sidebar"
        function toggle(): void { ShellState.toggleSidebar(); }
        function open(): void { ShellState.setSidebar(true); }
        function close(): void { ShellState.setSidebar(false); }
    }

    Rectangle {
        id: panel
        x: root.onRight ? (1 - root.progress) * (root.w + root.f) : -(1 - root.progress) * (root.w + root.f)
        y: 0
        width: root.w + root.f
        height: root.innerH + root.f * 2
        color: MaterialTheme.surfaceContainerLow
        radius: 0
        clip: true

        Flickable {
            id: flick
            anchors.fill: parent
            anchors.topMargin: root.f + root.px(2)
            anchors.bottomMargin: root.px(12) + root.calendarReserve
            anchors.leftMargin: root.f + root.px(16)
            anchors.rightMargin: root.px(16)
            contentWidth: width
            contentHeight: col.height
            clip: true
            boundsBehavior: Flickable.StopAtBounds

            Column {
                id: col
                width: flick.width
                spacing: root.px(12)

                // ---------- session row ----------
                Item {
                    width: parent.width
                    height: root.px(46)

                    Row {
                        anchors.left: parent.left
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: root.px(10)

                        Rectangle {
                            width: root.px(30)
                            height: width
                            radius: width / 2
                            color: MaterialTheme.primary
                            Rectangle {
                                anchors.centerIn: parent
                                width: root.px(8)
                                height: width
                                radius: width / 2
                                color: MaterialTheme.primaryInk
                            }
                        }

                        Column {
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: root.px(2)
                            Lb { text: "quick settings"; color: MaterialTheme.primary; px: root.px(9) }
                            Lb {
                                text: Qt.locale("en_US").toString(clock.date, "dddd · d MMMM").toUpperCase()
                                color: MaterialTheme.surfaceInk
                                px: root.px(11)
                            }
                        }
                    }

                }

                Divider { width: parent.width }

                // ---------- sliders ----------
                Column {
                    width: parent.width
                    spacing: root.px(10)

                    SliderRow {
                        width: parent.width
                        symbol: Audio.muted ? "volume_off" : "volume_up"
                        label: "volume"
                        value: Audio.volume
                        valueText: Math.round(Audio.volume * 100) + "%"
                        onMoved: (v) => Audio.setVolume(v)
                        onIconClicked: Audio.toggleMute()
                    }

                    SliderRow {
                        width: parent.width
                        symbol: "light_mode"
                        label: "brightness"
                        value: Brightness.value
                        valueText: Brightness.available ? Math.round(Brightness.value * 100) + "%" : "n/a"
                        interactive: Brightness.available
                        onMoved: (v) => Brightness.setValue(v)
                    }
                }

                // ---------- WARP ----------
                Rectangle {
                    id: warpTile
                    width: parent.width
                    height: root.px(66)
                    radius: Tokens.radius12
                    color: Warp.connected ? MaterialTheme.secondaryContainer : MaterialTheme.surfaceContainerHigh
                    border.width: Warp.connected ? 1 : 0
                    border.color: MaterialTheme.secondary

                    StateLayer {
                        anchors.fill: parent
                        radius: parent.radius
                        hovered: warpHover.hovered
                        pressed: warpTap.pressed
                        selected: Warp.connected
                    }

                    Row {
                        anchors.fill: parent
                        anchors.margins: root.px(12)
                        spacing: root.px(10)

                        Symbol {
                            anchors.verticalCenter: parent.verticalCenter
                            text: "vpn_key"
                            px: root.px(22)
                            color: Warp.connected ? MaterialTheme.secondaryContainerInk : MaterialTheme.surfaceVariantInk
                        }

                        Column {
                            anchors.verticalCenter: parent.verticalCenter
                            width: parent.width - root.px(112)
                            spacing: root.px(1)

                            Text {
                                width: parent.width
                                text: "Cloudflare WARP"
                                font.family: Tokens.fontUi
                                font.pixelSize: root.px(13)
                                font.weight: Font.Medium
                                color: Warp.connected ? MaterialTheme.secondaryContainerInk : MaterialTheme.surfaceInk
                            }

                            Lb {
                                width: parent.width
                                text: Warp.busy ? "connecting…"
                                    : Warp.available
                                        ? Warp.statusText
                                        : "not installed / unavailable"
                                color: Warp.connected ? MaterialTheme.secondaryContainerInk : MaterialTheme.surfaceVariantInk
                                px: root.px(9)
                                elide: Text.ElideRight
                            }
                        }

                        Rectangle {
                            anchors.verticalCenter: parent.verticalCenter
                            width: root.px(42)
                            height: root.px(24)
                            radius: height / 2
                            color: Warp.connected ? MaterialTheme.primary : MaterialTheme.surfaceContainerHighest

                            Rectangle {
                                width: root.px(18)
                                height: width
                                radius: width / 2
                                y: (parent.height - height) / 2
                                x: Warp.connected ? parent.width - width - root.px(3) : root.px(3)
                                color: Warp.connected ? MaterialTheme.primaryInk : MaterialTheme.surfaceVariantInk
                                Behavior on x { NumberAnimation { duration: Motion.duration(Motion.fast) } }
                            }
                        }
                    }

                    HoverHandler { id: warpHover; cursorShape: Qt.PointingHandCursor }
                    TapHandler { id: warpTap; onTapped: Warp.toggle() }
                }

                // ---------- quick toggles ----------
                Column {
                    id: quickGrid
                    width: parent.width
                    visible: ShellState.sidebarToggles
                    spacing: root.px(8)

                    Row {
                        width: parent.width
                        spacing: root.px(8)

                        ToggleTile {
                            width: (quickGrid.width - root.px(8)) / 2
                            title: "Wi-Fi"
                            subtitle: Connectivity.wifiEnabled
                                ? (Connectivity.wifiName || "not connected")
                                : "off"
                            symbol: Connectivity.wifiEnabled ? "wifi" : "wifi_off"
                            on: Connectivity.wifiEnabled
                            onClicked: Connectivity.toggleWifi()
                        }

                        ToggleTile {
                            width: (quickGrid.width - root.px(8)) / 2
                            title: "Bluetooth"
                            subtitle: Connectivity.bluetoothEnabled
                                ? (Connectivity.btConnected ? Connectivity.btConnected.name : "on")
                                : "off"
                            symbol: Connectivity.bluetoothEnabled ? "bluetooth" : "bluetooth_disabled"
                            on: Connectivity.bluetoothEnabled
                            onClicked: Connectivity.toggleBluetooth()
                        }
                    }

                    ToggleTile {
                        width: quickGrid.width
                        title: "Game mode"
                        subtitle: GameMode.enabled ? "on · no blur" : "off"
                        symbol: "sports_esports"
                        on: GameMode.enabled
                        onClicked: GameMode.toggle()
                    }
                }

                Divider { width: parent.width }

                // ---------- media ----------
                Surface {
                    width: parent.width
                    height: root.px(108)
                    visible: ShellState.sidebarMedia
                    level: 3
                    radius: Tokens.radius12

                    Row {
                        anchors.fill: parent
                        anchors.margins: root.px(12)
                        spacing: root.px(12)

                        Rectangle {
                            width: root.px(84)
                            height: root.px(84)
                            radius: Tokens.radius6
                            color: MaterialTheme.surfaceContainerHighest
                            clip: true

                            Image {
                                anchors.fill: parent
                                source: Media.artUrl
                                fillMode: Image.PreserveAspectCrop
                                asynchronous: true
                                visible: status === Image.Ready
                            }

                            Symbol {
                                anchors.centerIn: parent
                                visible: Media.artUrl === ""
                                text: "music_note"
                                px: root.px(24)
                                color: MaterialTheme.surfaceVariantInk
                            }
                        }

                        Column {
                            width: parent.width - root.px(106)
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: root.px(2)

                            Lb {
                                text: Media.player ? "now playing · " + Media.identity : "media · idle"
                                color: MaterialTheme.primary
                                px: root.px(9)
                                elide: Text.ElideRight
                                width: parent.width
                            }

                            Text {
                                width: parent.width
                                text: Media.player ? (Media.title || "unknown title") : "nothing on"
                                elide: Text.ElideRight
                                font.family: Tokens.fontUi
                                font.pixelSize: root.px(15)
                                font.weight: Font.DemiBold
                                color: MaterialTheme.surfaceInk
                            }

                            Text {
                                width: parent.width
                                text: Media.player ? (Media.artist || "unknown artist") : "mpris"
                                elide: Text.ElideRight
                                font.family: Tokens.fontUi
                                font.pixelSize: root.px(11)
                                color: MaterialTheme.surfaceVariantInk
                            }

                            Seg {
                                width: parent.width
                                height: root.px(3)
                                n: 24
                                f: Media.progress()
                                segmentSpacing: root.px(2)
                            }

                            Row {
                                spacing: root.px(14)
                                Symbol {
                                    text: "skip_previous"
                                    px: root.px(14)
                                    color: Media.player && Media.player.canGoPrevious ? MaterialTheme.surfaceInk : MaterialTheme.disabledLayer
                                    HoverHandler { cursorShape: Qt.PointingHandCursor }
                                    TapHandler { onTapped: Media.previous() }
                                }
                                Symbol {
                                    text: Media.playing ? "pause" : "play_arrow"
                                    px: root.px(20)
                                    color: Media.player && Media.player.canTogglePlaying ? MaterialTheme.primary : MaterialTheme.disabledLayer
                                    HoverHandler { cursorShape: Qt.PointingHandCursor }
                                    TapHandler { onTapped: Media.toggle() }
                                }
                                Symbol {
                                    text: "skip_next"
                                    px: root.px(14)
                                    color: Media.player && Media.player.canGoNext ? MaterialTheme.surfaceInk : MaterialTheme.disabledLayer
                                    HoverHandler { cursorShape: Qt.PointingHandCursor }
                                    TapHandler { onTapped: Media.next() }
                                }
                            }
                        }
                    }
                }

                Divider { width: parent.width }

                // ---------- notifications ----------
                Item {
                    width: parent.width
                    height: ShellState.sidebarNotifications ? root.px(26) : 0
                    visible: ShellState.sidebarNotifications

                    Lb {
                        anchors.left: parent.left
                        anchors.verticalCenter: parent.verticalCenter
                        text: "notifications · " + Notifications.count
                        color: MaterialTheme.surfaceVariantInk
                        px: root.px(10)
                    }

                    Lb {
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        visible: Notifications.count > 0
                        text: "clear all"
                        color: MaterialTheme.primary
                        px: root.px(10)
                        HoverHandler { cursorShape: Qt.PointingHandCursor }
                        TapHandler { onTapped: Notifications.clear() }
                    }
                }

                Column {
                    width: parent.width
                    spacing: root.px(8)

                    Rectangle {
                        width: parent.width
                        height: root.px(52)
                        radius: Tokens.radius12
                        color: MaterialTheme.surfaceContainer
                        visible: Notifications.count === 0

                        Text {
                            anchors.centerIn: parent
                            text: "quiet. nothing needs you."
                            font.family: Tokens.fontUi
                            font.pixelSize: root.px(12)
                            color: MaterialTheme.surfaceVariantInk
                        }
                    }

                    Repeater {
                        model: Notifications.list

                        Rectangle {
                            required property var modelData
                            width: parent.width
                            height: noteCol.height + root.px(22)
                            radius: Tokens.radius12
                            color: MaterialTheme.surfaceContainer
                            clip: true

                            Rectangle {
                                anchors.left: parent.left
                                anchors.top: parent.top
                                anchors.bottom: parent.bottom
                                width: root.px(2)
                                color: modelData.urgency === NotificationUrgency.Critical ? MaterialTheme.error : MaterialTheme.primary
                                opacity: 0.9
                            }

                            Column {
                                id: noteCol
                                x: root.px(12)
                                y: root.px(9)
                                width: parent.width - root.px(42)
                                spacing: root.px(2)

                                Row {
                                    width: parent.width
                                    spacing: root.px(8)
                                    Lb {
                                        text: modelData.appName || "app"
                                        color: MaterialTheme.primary
                                        px: root.px(9)
                                    }
                                    Lb {
                                        text: modelData.urgency === NotificationUrgency.Critical ? "critical" : "now"
                                        color: modelData.urgency === NotificationUrgency.Critical ? MaterialTheme.error : MaterialTheme.surfaceVariantInk
                                        px: root.px(9)
                                    }
                                }

                                Text {
                                    width: parent.width
                                    text: modelData.summary || modelData.body || "notification"
                                    elide: Text.ElideRight
                                    font.family: Tokens.fontUi
                                    font.pixelSize: root.px(12)
                                    font.weight: Font.DemiBold
                                    color: MaterialTheme.surfaceInk
                                }

                                Text {
                                    width: parent.width
                                    visible: !!modelData.body && modelData.body !== modelData.summary
                                    text: modelData.body || ""
                                    elide: Text.ElideRight
                                    maximumLineCount: 2
                                    wrapMode: Text.Wrap
                                    font.family: Tokens.fontUi
                                    font.pixelSize: root.px(10)
                                    color: MaterialTheme.surfaceVariantInk
                                }

                                Row {
                                    spacing: root.px(6)
                                    visible: modelData.actions && modelData.actions.length > 0
                                    Repeater {
                                        model: modelData.actions ? modelData.actions.slice(0, 2) : []
                                        SignalButton {
                                            required property var modelData
                                            label: modelData.text
                                            onClicked: modelData.invoke()
                                        }
                                    }
                                }
                            }

                            Symbol {
                                anchors.right: parent.right
                                anchors.top: parent.top
                                anchors.margins: root.px(9)
                                text: "close"
                                px: root.px(12)
                                color: MaterialTheme.surfaceVariantInk
                                HoverHandler { cursorShape: Qt.PointingHandCursor }
                                TapHandler { onTapped: Notifications.dismiss(modelData) }
                            }
                        }
                    }
                }

                Divider { width: parent.width }
            }
        }

        CalendarMini {
            id: calendar
            visible: ShellState.sidebarCalendar
            height: ShellState.sidebarCalendar ? implicitHeight : 0
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: root.px(12)
            width: root.w - root.px(56)
            scale: root.s
            today: clock.date
            collapsed: ShellState.calendarCollapsed
            onToggleRequested: ShellState.calendarCollapsed = !ShellState.calendarCollapsed
            onHeightChanged: root.calendarReserve = height + root.px(10)
            Component.onCompleted: root.calendarReserve = height + root.px(10)
            Behavior on height {
                NumberAnimation {
                    duration: Motion.duration(Motion.normal)
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Motion.emphasizedDecelerate
                }
            }
        }
    }

    // ---- inline components ----

    component ToggleTile: Rectangle {
        id: tile
        property string title
        property string subtitle
        property string symbol: ""
        property bool on: false
        property bool interactive: true
        signal clicked()

        width: 180
        height: root.px(60)
        radius: Tokens.radius12
        color: tile.on ? MaterialTheme.secondaryContainer : MaterialTheme.surfaceContainerHigh
        Behavior on color { ColorAnimation { duration: Motion.duration(Motion.fast) } }
        border.width: tile.on ? 1 : 0
        border.color: MaterialTheme.secondary
        opacity: tile.interactive ? 1 : 0.72

        StateLayer {
            anchors.fill: parent
            radius: parent.radius
            hovered: tileHover.hovered && tile.interactive
            pressed: tileTap.pressed && tile.interactive
            selected: tile.on
        }

        Row {
            anchors.fill: parent
            anchors.margins: root.px(10)
            spacing: root.px(8)

            Symbol {
                anchors.verticalCenter: parent.verticalCenter
                text: tile.symbol
                px: root.px(18)
                filled: tile.on
                color: tile.on ? MaterialTheme.secondaryContainerInk : MaterialTheme.surfaceVariantInk
            }

            Column {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - root.px(30)
                spacing: root.px(1)

                Text {
                    width: parent.width
                    text: tile.title
                    elide: Text.ElideRight
                    font.family: Tokens.fontUi
                    font.pixelSize: root.px(12)
                    font.weight: Font.Medium
                    color: tile.on ? MaterialTheme.secondaryContainerInk : MaterialTheme.surfaceInk
                }
                Lb {
                    width: parent.width
                    text: tile.subtitle
                    elide: Text.ElideRight
                    px: root.px(9)
                    color: tile.on ? MaterialTheme.secondaryContainerInk : MaterialTheme.surfaceVariantInk
                }
            }
        }

        HoverHandler {
            id: tileHover
            cursorShape: tile.interactive ? Qt.PointingHandCursor : Qt.ArrowCursor
        }
        TapHandler {
            id: tileTap
            enabled: tile.interactive
            onTapped: tile.clicked()
        }
    }

    component SliderRow: Item {
        id: slider
        property string symbol: ""
        property string label
        property string valueText
        property real value: 0
        property bool interactive: true
        signal moved(real v)
        signal iconClicked()

        width: 200
        height: root.px(40)
        opacity: slider.interactive ? 1 : 0.38

        Row {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            spacing: root.px(8)

            Symbol {
                text: slider.symbol
                px: root.px(16)
                color: MaterialTheme.surfaceVariantInk
                HoverHandler { cursorShape: Qt.PointingHandCursor }
                TapHandler { onTapped: slider.iconClicked() }
            }

            Lb {
                anchors.verticalCenter: parent.verticalCenter
                text: slider.label
                px: root.px(10)
            }

            Item { width: Math.max(0, parent.width - root.px(120)); height: 1 }

            Lb {
                anchors.verticalCenter: parent.verticalCenter
                text: slider.valueText
                color: MaterialTheme.surfaceInk
                px: root.px(10)
            }
        }

        Item {
            id: trackArea
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            height: root.px(16)

            Rectangle {
                id: track
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width
                height: root.px(3)
                radius: height / 2
                color: MaterialTheme.surfaceContainerHighest

                Rectangle {
                    width: track.width * Math.max(0, Math.min(1, slider.value))
                    height: parent.height
                    radius: parent.radius
                    color: MaterialTheme.primary
                }

                Rectangle {
                    x: Math.max(0, Math.min(track.width - width, track.width * slider.value - width / 2))
                    anchors.verticalCenter: parent.verticalCenter
                    width: root.px(11)
                    height: width
                    radius: width / 2
                    color: MaterialTheme.primary
                }
            }

            MouseArea {
                anchors.fill: parent
                enabled: slider.interactive
                hoverEnabled: true
                preventStealing: true
                cursorShape: Qt.PointingHandCursor
                function setFromX(px) {
                    slider.moved(Math.max(0.01, Math.min(1, px / Math.max(1, track.width))));
                }
                onPressed: (mouse) => setFromX(mouse.x)
                onPositionChanged: (mouse) => { if (pressed) setFromX(mouse.x); }
            }
        }
    }
}
