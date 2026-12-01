import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import "../theme"
import "../components"
import "../services"

// Dashboard: выезжает из-под бара, примыкает к бару/сайдбару, без scrim и blur.
PanelWindow {
    id: root

    required property var screenData
    property var layout: null
    property int tab: 0

    readonly property bool open: ShellState.dashboardOpen
    readonly property real s: root.layout ? root.layout.scale : 1
    readonly property int f: root.layout ? root.layout.f : 0
    readonly property int barH: root.layout ? root.layout.barHeight : 40
    readonly property int sideInset: (ShellState.sidebarOpen && ShellState.sidebarSide !== "right" && root.layout) ? root.layout.sidebarWidth : 0
    readonly property int tabCount: 4

    property real progress: root.open ? 1 : 0
    property real tabFade: 1
    onTabChanged: { root.tabFade = 0.35; tabFadeAnim.restart(); }
    NumberAnimation { id: tabFadeAnim; target: root; property: "tabFade"; from: 0.35; to: 1; duration: Motion.duration(Motion.fast); easing.type: Easing.BezierSpline; easing.bezierCurve: Motion.emphasizedDecelerate }
    Behavior on progress {
        NumberAnimation {
            duration: Motion.duration(Motion.normal)
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Motion.emphasizedDecelerate
        }
    }

    function px(v) { return Math.round(v * root.s); }

    screen: root.screenData
    anchors {
        top: true
        left: true
    }
    margins {
        top: root.f + root.barH
        left: root.f + root.sideInset
    }
    implicitWidth: root.px(680)
    implicitHeight: root.px(548)
    color: "transparent"
    visible: root.open || root.progress > 0.001
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.namespace: "stylishshell-dashboard"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    SystemClock { id: clock; precision: SystemClock.Minutes }

    Binding {
        target: SysStats
        property: "active"
        value: root.visible && (root.tab === 0 || root.tab === 2)
    }
    Binding {
        target: Weather
        property: "active"
        value: root.visible && (root.tab === 0 || root.tab === 3)
    }
    Binding {
        target: Lyrics
        property: "dashboardActive"
        value: root.visible && root.tab === 1
    }

    IpcHandler {
        target: "dashboard"
        function toggle(): void { ShellState.toggleDashboard(); }
        function open(): void { ShellState.setDashboard(true); }
        function close(): void { ShellState.setDashboard(false); }
        function setTab(i: int): void { root.tab = Math.max(0, Math.min(3, i)); }
    }

    Item {
        anchors.fill: parent
        clip: true

        Rectangle {
            id: panel
            width: parent.width
            height: parent.height
            y: (1 - root.progress) * -height
            color: MaterialTheme.surfaceContainer
            topLeftRadius: 0
            topRightRadius: 0
            bottomLeftRadius: Tokens.radius18
            bottomRightRadius: Tokens.radius18
            clip: true

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: root.px(20)
                spacing: root.px(12)

                RowLayout {
                    Layout.fillWidth: true
                    Layout.preferredHeight: root.px(44)
                    spacing: root.px(6)

                    TabButton { index: 0; label: "Overview"; glyph: "▦" }
                    TabButton { index: 1; label: "Media"; glyph: "♪" }
                    TabButton { index: 2; label: "Performance"; glyph: "▤" }
                    TabButton { index: 3; label: "Weather"; glyph: "☁" }

                    Item { Layout.fillWidth: true }

                }

                Divider { Layout.fillWidth: true }

                Item {
                    Layout.fillWidth: true
                    Layout.fillHeight: true

                    Loader { anchors.fill: parent; active: root.tab === 0; sourceComponent: overviewTab; opacity: root.tabFade }
                    Loader { anchors.fill: parent; active: root.tab === 1; sourceComponent: mediaTab; opacity: root.tabFade }
                    Loader { anchors.fill: parent; active: root.tab === 2; sourceComponent: performanceTab; opacity: root.tabFade }
                    Loader { anchors.fill: parent; active: root.tab === 3; sourceComponent: weatherTab; opacity: root.tabFade }
                }
            }
        }
    }

    // ==================== tabs ====================

    Component {
        id: overviewTab

        RowLayout {
            anchors.fill: parent
            spacing: root.px(18)

            ColumnLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: root.px(8)

                Num {
                    text: Qt.formatTime(clock.date, "HH:mm")
                    font.pixelSize: root.px(96)
                    color: MaterialTheme.surfaceInk
                }

                Lb {
                    text: Qt.locale("en_US").toString(clock.date, "dddd · d MMMM").toUpperCase()
                    color: MaterialTheme.surfaceVariantInk
                    px: root.px(11)
                }

                RowLayout {
                    Layout.fillWidth: true
                    Layout.topMargin: root.px(8)
                    spacing: root.px(12)

                    Text {
                        text: Weather.ok ? Weather.weatherSymbol(Weather.current.code) : "·"
                        font.pixelSize: root.px(30)
                        color: MaterialTheme.primary
                    }

                    ColumnLayout {
                        spacing: 0
                        Num {
                            text: Weather.ok ? Math.round(Weather.current.temp) + "°" : "--"
                            font.pixelSize: root.px(40)
                        }
                        Lb {
                            text: Weather.ok
                                ? Weather.weatherName(Weather.current.code) + " · " + (Weather.city || "local")
                                : (Weather.loading ? "syncing weather" : "weather unavailable")
                            px: root.px(9)
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }
                    }

                    Item { Layout.fillWidth: true }

                    ColumnLayout {
                        spacing: 1
                        Lb { text: "humidity"; px: root.px(8) }
                        Lb { text: Weather.ok ? Weather.current.humidity + "%" : "—"; color: MaterialTheme.surfaceInk; px: root.px(10) }
                        Lb { text: "wind"; px: root.px(8) }
                        Lb { text: Weather.ok ? Weather.current.wind + " km/h" : "—"; color: MaterialTheme.surfaceInk; px: root.px(10) }
                    }
                }

                Divider { Layout.fillWidth: true; Layout.topMargin: root.px(4) }

                Item { Layout.fillHeight: true }

                Surface {
                    Layout.fillWidth: true
                    Layout.preferredHeight: root.px(92)
                    level: 3
                    radius: Tokens.radius12

                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: root.px(10)
                        spacing: root.px(10)

                        Rectangle {
                            Layout.preferredWidth: root.px(70)
                            Layout.preferredHeight: root.px(70)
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
                            Icon {
                                anchors.centerIn: parent
                                visible: Media.artUrl === ""
                                text: "\u{F057E}"
                                px: root.px(22)
                                color: MaterialTheme.surfaceVariantInk
                            }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 1
                            Lb { text: Media.player ? "now playing · " + Media.identity : "media · idle"; color: MaterialTheme.primary; px: root.px(8) }
                            Text {
                                Layout.fillWidth: true
                                text: Media.player ? (Media.title || "unknown title") : "nothing on"
                                elide: Text.ElideRight
                                font.family: Tokens.fontUi
                                font.pixelSize: root.px(13)
                                font.weight: Font.DemiBold
                                color: MaterialTheme.surfaceInk
                            }
                            Lb { text: Media.player ? Media.artist : "mpris"; elide: Text.ElideRight; Layout.fillWidth: true; px: root.px(9) }
                        }

                        Symbol {
                            text: Media.playing ? "pause" : "play_arrow"
                            px: root.px(20)
                            color: Media.player ? MaterialTheme.primary : MaterialTheme.disabledLayer
                            HoverHandler { cursorShape: Qt.PointingHandCursor }
                            TapHandler { onTapped: Media.toggle() }
                        }
                    }
                }
            }

            ColumnLayout {
                Layout.preferredWidth: root.px(238)
                Layout.fillHeight: true
                spacing: root.px(12)

                RowLayout {
                    Layout.fillWidth: true
                    Layout.preferredHeight: root.px(150)
                    spacing: root.px(10)

                    Surface {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        level: 3
                        radius: Tokens.radius12

                        Item {
                            anchors.fill: parent
                            anchors.margins: root.px(10)
                            Ring { anchors.fill: parent; f: SysStats.cpu; n: 32; dotSize: root.px(3) }
                            Column {
                                anchors.centerIn: parent
                                Num { anchors.horizontalCenter: parent.horizontalCenter; text: Math.round(SysStats.cpu * 100) + "%"; font.pixelSize: root.px(30) }
                                Lb { anchors.horizontalCenter: parent.horizontalCenter; text: "cpu"; px: root.px(8) }
                            }
                        }
                    }

                    Surface {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        level: 3
                        radius: Tokens.radius12

                        Item {
                            anchors.fill: parent
                            anchors.margins: root.px(10)
                            Ring { anchors.fill: parent; f: SysStats.mem; n: 32; dotSize: root.px(3) }
                            Column {
                                anchors.centerIn: parent
                                Num { anchors.horizontalCenter: parent.horizontalCenter; text: Math.round(SysStats.mem * 100) + "%"; font.pixelSize: root.px(30) }
                                Lb { anchors.horizontalCenter: parent.horizontalCenter; text: "memory"; px: root.px(8) }
                            }
                        }
                    }
                }

                Surface {
                    id: cavaCard
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    level: 3
                    radius: Tokens.radius12
                    property real phase: 0

                    NumberAnimation on phase {
                        from: 0
                        to: 1
                        duration: 2400
                        loops: Animation.Infinite
                        running: Media.playing
                    }

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: root.px(12)
                        spacing: root.px(4)

                        Lb { text: Media.playing ? "cava · live" : "cava · idle"; color: MaterialTheme.primary; px: root.px(9) }
                        Lb { text: "spectrum follows primary"; px: root.px(8) }
                        Item { Layout.fillHeight: true }
                        PulseLine {
                            Layout.fillWidth: true
                            Layout.preferredHeight: root.px(92)
                            bars: Cava.bars
                            phase: cavaCard.phase
                            amplitude: root.px(22)
                            lineWidth: root.px(2)
                            lineColor: MaterialTheme.primary
                        }
                    }
                }
            }
        }
    }

    Component {
        id: mediaTab

        RowLayout {
            anchors.fill: parent
            spacing: root.px(20)

            ColumnLayout {
                Layout.preferredWidth: root.px(220)
                Layout.fillHeight: true
                spacing: root.px(10)

                Rectangle {
                    Layout.preferredWidth: root.px(200)
                    Layout.preferredHeight: root.px(200)
                    radius: Tokens.radius12
                    color: MaterialTheme.surfaceContainerHighest
                    clip: true
                    Image {
                        anchors.fill: parent
                        source: Media.artUrl
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                        visible: status === Image.Ready
                    }
                    Icon {
                        anchors.centerIn: parent
                        visible: Media.artUrl === ""
                        text: "\u{F057E}"
                        px: root.px(46)
                        color: MaterialTheme.surfaceVariantInk
                    }
                }

                Lb { text: "players · " + Media.players.length; px: root.px(9) }

                Repeater {
                    model: Media.players
                    Rectangle {
                        required property var modelData
                        Layout.fillWidth: true
                        Layout.preferredHeight: root.px(34)
                        radius: Tokens.radius6
                        color: Media.player === modelData ? MaterialTheme.secondaryContainer : MaterialTheme.surfaceContainerHigh
                        RowLayout {
                            anchors.fill: parent
                            anchors.margins: 8
                            spacing: 8
                            Lb { text: modelData.identity; color: Media.player === modelData ? MaterialTheme.secondaryContainerInk : MaterialTheme.surfaceVariantInk; px: root.px(9); Layout.fillWidth: true; elide: Text.ElideRight }
                            Lb { text: modelData.isPlaying ? "playing" : "idle"; color: MaterialTheme.primary; px: root.px(8) }
                        }
                        HoverHandler { cursorShape: Qt.PointingHandCursor }
                        TapHandler { onTapped: Media.select(modelData) }
                    }
                }

                Item { Layout.fillHeight: true }
            }

            ColumnLayout {
                id: mediaColumn
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: root.px(8)

                Lb { text: Media.player ? "now playing · " + Media.identity : "media · idle"; color: MaterialTheme.primary; px: root.px(9) }

                Text {
                    Layout.fillWidth: true
                    text: Media.player ? (Media.title || "unknown title") : "nothing on"
                    elide: Text.ElideRight
                    font.family: Tokens.fontUi
                    font.pixelSize: root.px(26)
                    font.weight: Font.DemiBold
                    color: MaterialTheme.surfaceInk
                }

                Text {
                    Layout.fillWidth: true
                    text: Media.player ? (Media.artist || "unknown artist") : "mpris"
                    elide: Text.ElideRight
                    font.family: Tokens.fontUi
                    font.pixelSize: root.px(15)
                    color: MaterialTheme.surfaceVariantInk
                }

                Lb { text: Media.player ? (Media.album || "") : ""; elide: Text.ElideRight; Layout.fillWidth: true; px: root.px(9) }

                Surface {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    level: 3
                    radius: Tokens.radius12

                    Column {
                        anchors.fill: parent
                        anchors.margins: root.px(12)
                        spacing: root.px(5)

                        Row {
                            width: parent.width
                            Lb { text: "lyrics"; color: MaterialTheme.primary; px: root.px(8) }
                            Item { width: Math.max(0, parent.width - 160); height: 1 }
                            Lb { text: Lyrics.ok ? Lyrics.source : "lrclib"; px: root.px(8); elide: Text.ElideRight }
                        }

                        Column {
                            width: parent.width
                            spacing: root.px(4)
                            visible: Lyrics.displayLines.length > 0

                            Repeater {
                                model: Lyrics.displayLines

                                Text {
                                    required property string modelData
                                    required property int index
                                    width: parent.width
                                    text: modelData
                                    wrapMode: Text.Wrap
                                    maximumLineCount: 2
                                    elide: Text.ElideRight
                                    font.family: Tokens.fontUi
                                    font.pixelSize: root.px(index === Lyrics.displayActive ? 16 : 12)
                                    font.weight: index === Lyrics.displayActive ? Font.DemiBold : Font.Normal
                                    color: index === Lyrics.displayActive ? MaterialTheme.primary : MaterialTheme.surfaceVariantInk
                                    opacity: Math.abs(index - Lyrics.displayActive) > 2 ? 0.55 : 1
                                    Behavior on color { ColorAnimation { duration: Motion.duration(Motion.fast) } }
                                    Behavior on opacity { NumberAnimation { duration: Motion.duration(Motion.fast) } }
                                }
                            }
                        }

                        Text {
                            width: parent.width
                            visible: Lyrics.displayLines.length === 0
                            text: Lyrics.loading ? "searching lyrics…"
                                : Lyrics.instrumental ? "instrumental"
                                : Media.player ? "no lyrics found" : "nothing playing"
                            wrapMode: Text.Wrap
                            font.family: Tokens.fontUi
                            font.pixelSize: root.px(12)
                            color: MaterialTheme.surfaceVariantInk
                        }
                    }
                }

                Seg { Layout.fillWidth: true; Layout.preferredHeight: root.px(4); n: 32; f: Media.progress() }
                RowLayout {
                    Layout.fillWidth: true
                    Lb { text: Media.time(Media.position); px: root.px(9) }
                    Item { Layout.fillWidth: true }
                    Lb { text: Media.player ? Media.time(Media.length) : "0:00"; px: root.px(9) }
                }

                Row {
                    Layout.alignment: Qt.AlignHCenter
                    spacing: root.px(24)
                    Symbol {
                        text: "skip_previous"
                        px: root.px(22)
                        color: Media.player && Media.player.canGoPrevious ? MaterialTheme.surfaceInk : MaterialTheme.disabledLayer
                        HoverHandler { cursorShape: Qt.PointingHandCursor }
                        TapHandler { onTapped: Media.previous() }
                    }
                    Symbol {
                        text: Media.playing ? "pause" : "play_arrow"
                        px: root.px(34)
                        color: Media.player && Media.player.canTogglePlaying ? MaterialTheme.primary : MaterialTheme.disabledLayer
                        HoverHandler { cursorShape: Qt.PointingHandCursor }
                        TapHandler { onTapped: Media.toggle() }
                    }
                    Symbol {
                        text: "skip_next"
                        px: root.px(22)
                        color: Media.player && Media.player.canGoNext ? MaterialTheme.surfaceInk : MaterialTheme.disabledLayer
                        HoverHandler { cursorShape: Qt.PointingHandCursor }
                        TapHandler { onTapped: Media.next() }
                    }
                }

                Lb { text: "cava · spectrum"; px: root.px(9) }
                Visualizer {
                    Layout.fillWidth: true
                    Layout.preferredHeight: root.px(54)
                    bars: Cava.bars
                    mode: "dots"
                    columns: 18
                    rows: 9
                }
            }
        }
    }

    Component {
        id: performanceTab

        GridLayout {
            anchors.fill: parent
            columns: 2
            columnSpacing: root.px(10)
            rowSpacing: root.px(10)

            PerfCard {
                title: "cpu"
                value: Math.round(SysStats.cpu * 100) + "%"
                sub: SysStats.load || "load"
                values: SysStats.cpuHistory
            }
            PerfCard {
                title: "memory"
                value: Math.round(SysStats.mem * 100) + "%"
                sub: SysStats.memUsed.toFixed(1) + " / " + SysStats.memTotal.toFixed(0) + " GiB"
                values: SysStats.memHistory
            }
            PerfCard {
                title: "swap"
                value: Math.round(SysStats.swap * 100) + "%"
                sub: SysStats.swapUsed.toFixed(1) + " GiB used"
                values: SysStats.memHistory
            }
            PerfCard {
                title: "temperature"
                value: SysStats.cpuTemp > 0 ? Math.round(SysStats.cpuTemp) + "°" : "—"
                sub: "cpu package"
                values: SysStats.cpuHistory
            }
            PerfCard {
                title: "gpu"
                value: SysStats.gpuAvailable ? Math.round(SysStats.gpu * 100) + "%" : "—"
                sub: SysStats.gpuAvailable ? "drm / amdgpu" : "no sysfs gpu"
                values: SysStats.gpuHistory
            }
            PerfCard {
                title: "network"
                value: SysStats.rx >= 1048576 ? (SysStats.rx / 1048576).toFixed(1) + " MB/s" : Math.round(SysStats.rx / 1024) + " KB/s"
                sub: "tx " + (SysStats.tx >= 1048576 ? (SysStats.tx / 1048576).toFixed(1) : Math.round(SysStats.tx / 1024)) + " · " + (SysStats.iface || "—")
                values: SysStats.netHistory
            }
            PerfCard {
                title: "disk"
                value: SysStats.disks.length ? Math.round(SysStats.disks[0].used * 100) + "%" : "—"
                sub: SysStats.disks.length ? SysStats.disks[0].mount : "root"
                values: [SysStats.disks.length ? SysStats.disks[0].used : 0]
            }
            PerfCard {
                title: "session"
                value: SysStats.disks.length + " disks"
                sub: "polling 2 s · dashboard only"
                values: SysStats.cpuHistory
            }
        }
    }

    Component {
        id: weatherTab

        ColumnLayout {
            anchors.fill: parent
            spacing: root.px(10)

            RowLayout {
                Layout.fillWidth: true
                spacing: root.px(16)

                Text {
                    text: Weather.ok ? Weather.weatherSymbol(Weather.current.code) : "·"
                    font.pixelSize: root.px(54)
                    color: MaterialTheme.primary
                }
                ColumnLayout {
                    spacing: 1
                    Num { text: Weather.ok ? Math.round(Weather.current.temp) + "°" : "--"; font.pixelSize: root.px(64) }
                    Lb { text: Weather.ok ? Weather.weatherName(Weather.current.code) : (Weather.loading ? "syncing" : "unavailable"); px: root.px(10) }
                }
                Item { Layout.fillWidth: true }
                ColumnLayout {
                    spacing: 2
                    Lb { text: "location"; px: root.px(9) }
                    Lb { text: Weather.city || "—"; color: MaterialTheme.surfaceInk; px: root.px(12) }
                    Lb { text: Weather.timezone || ""; px: root.px(9) }
                }
            }

            Divider { Layout.fillWidth: true }

            Lb { text: "next hours"; px: root.px(9) }
            RowLayout {
                Layout.fillWidth: true
                spacing: root.px(6)
                Repeater {
                    model: Weather.hourly
                    ColumnLayout {
                        required property var modelData
                        Layout.fillWidth: true
                        spacing: 1
                        Lb { text: Weather.hourLabel(modelData.time); horizontalAlignment: Text.AlignHCenter; Layout.fillWidth: true; px: root.px(8) }
                        Text { text: Weather.weatherSymbol(modelData.code); horizontalAlignment: Text.AlignHCenter; Layout.fillWidth: true; font.pixelSize: root.px(16); color: MaterialTheme.primary }
                        Num { text: Math.round(modelData.temp) + "°"; horizontalAlignment: Text.AlignHCenter; Layout.fillWidth: true; font.pixelSize: root.px(17) }
                    }
                }
            }

            Divider { Layout.fillWidth: true }

            Lb { text: "7 days"; px: root.px(9) }
            ColumnLayout {
                Layout.fillWidth: true
                spacing: root.px(3)
                Repeater {
                    model: Weather.daily
                    RowLayout {
                        required property var modelData
                        Layout.fillWidth: true
                        spacing: root.px(8)
                        Lb { text: Weather.dayLabel(modelData.date); Layout.preferredWidth: root.px(38); px: root.px(9) }
                        Text { text: Weather.weatherSymbol(modelData.code); font.pixelSize: root.px(15); color: MaterialTheme.primary }
                        Lb { text: Weather.weatherName(modelData.code); Layout.fillWidth: true; elide: Text.ElideRight; px: root.px(9) }
                        Num { text: Math.round(modelData.max) + "°"; font.pixelSize: root.px(18) }
                        Lb { text: "/ " + Math.round(modelData.min) + "°"; px: root.px(9) }
                    }
                }
            }
        }
    }

    // ==================== inline components ====================

    component TabButton: Item {
        id: tabButton
        property int index: 0
        property string label: ""
        property string glyph: ""
        readonly property bool selected: root.tab === tabButton.index

        Layout.preferredWidth: root.px(88)
        Layout.preferredHeight: root.px(44)

        StateLayer {
            anchors.fill: parent
            radius: Tokens.radius6
            hovered: tabHover.hovered
        }

        Rectangle {
            visible: opacity > 0.01
            opacity: tabButton.selected ? 1 : 0
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            width: parent.width - root.px(18)
            height: root.px(2)
            radius: height / 2
            color: MaterialTheme.primary
            Behavior on opacity { NumberAnimation { duration: Motion.duration(Motion.fast) } }
        }

        Column {
            anchors.centerIn: parent
            spacing: root.px(1)

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: tabButton.glyph
                font.pixelSize: root.px(15)
                color: tabButton.selected ? MaterialTheme.primary : MaterialTheme.surfaceVariantInk
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: tabButton.label
                font.family: Tokens.fontUi
                font.pixelSize: root.px(10)
                font.weight: tabButton.selected ? Font.DemiBold : Font.Normal
                color: tabButton.selected ? MaterialTheme.primary : MaterialTheme.surfaceVariantInk
            }
        }

        HoverHandler { id: tabHover; cursorShape: Qt.PointingHandCursor }
        TapHandler { onTapped: root.tab = tabButton.index }
    }

    component MiniStat: Surface {
        id: stat
        property string label
        property string value
        property string sub

        Layout.fillWidth: true
        Layout.preferredHeight: root.px(64)
        level: 3
        radius: Tokens.radius12

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: root.px(10)
            spacing: 0
            Lb { text: stat.label; px: root.px(8) }
            Num { text: stat.value; font.pixelSize: root.px(24) }
            Lb { text: stat.sub; px: root.px(8); elide: Text.ElideRight; Layout.fillWidth: true }
        }
    }

    component PerfCard: Surface {
        id: card
        property string title
        property string value
        property string sub
        property var values: []

        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.preferredHeight: root.px(112)
        level: 3
        radius: Tokens.radius12

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: root.px(10)
            spacing: root.px(2)

            RowLayout {
                Layout.fillWidth: true
                Lb { text: card.title; px: root.px(8) }
                Item { Layout.fillWidth: true }
                Lb { text: card.sub; px: root.px(8); elide: Text.ElideRight; Layout.maximumWidth: root.px(150) }
            }

            Num { text: card.value; font.pixelSize: root.px(28) }

            Sparkline {
                Layout.fillWidth: true
                Layout.fillHeight: true
                values: card.values
                lineColor: MaterialTheme.primary
                fill: true
            }
        }
    }
}
