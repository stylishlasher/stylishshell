import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import "../theme"
import "../components"

// Витрина дизайн-системы: роли M3, поверхности, типографика, радиусы,
// состояния, движение и макет «Frame + влитые панели».
PanelWindow {
    id: root

    property var screenData: null
    screen: root.screenData

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "stylishshell-gallery"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    SystemClock { id: clock; precision: SystemClock.Minutes }

    // Безопасное закрытие только этого инстанса: `qs ipc -p src call gallery close`.
    // Кнопка «close» в шапке делает то же самое. Не использовать `pkill qs` — это убивает и rice.
    IpcHandler {
        target: "gallery"
        function close(): void { Qt.quit(); }
    }

    Rectangle {
        anchors.fill: parent
        color: MaterialTheme.surfaceContainerLowest
    }

    Stage {
        id: stage
        screen: root.screen

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: Tokens.space32
            spacing: Tokens.space24

            // ---------- header ----------
            Item {
                Layout.fillWidth: true
                Layout.preferredHeight: 92

                Row {
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: Tokens.space16

                    Rectangle {
                        width: 38
                        height: 38
                        radius: 19
                        color: MaterialTheme.primary
                        Rectangle {
                            anchors.centerIn: parent
                            width: 10
                            height: 10
                            radius: 5
                            color: MaterialTheme.primaryInk
                        }
                    }

                    Column {
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 2
                        Row {
                            spacing: 14
                            Num { text: "SIGNAL"; font.pixelSize: 46 }
                            Lb {
                                anchors.baseline: parent.bottom
                                text: "stylish shell"
                                px: Tokens.font12
                                color: MaterialTheme.primary
                            }
                        }
                        Lb { text: "phase 1 · design system · material you / glyph geometry" }
                    }
                }

                Row {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: Tokens.space24

                    Column {
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 2
                        Lb { text: "palette source"; horizontalAlignment: Text.AlignRight; width: parent.width }
                        Lb { text: MaterialTheme.source; color: MaterialTheme.primary; horizontalAlignment: Text.AlignRight; width: parent.width }
                    }

                    Column {
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 2
                        Lb { text: "scheme"; horizontalAlignment: Text.AlignRight; width: parent.width }
                        Lb { text: "tonal spot · dark"; color: MaterialTheme.surfaceInk; horizontalAlignment: Text.AlignRight; width: parent.width }
                    }

                    Column {
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 1
                        Num {
                            text: Qt.formatTime(clock.date, "HH:mm")
                            font.pixelSize: 44
                            horizontalAlignment: Text.AlignRight
                        }
                        Lb {
                            text: Qt.locale("en_US").toString(clock.date, "ddd d MMM")
                            horizontalAlignment: Text.AlignRight
                        }
                    }

                    // Закрывает только этот процесс Gallery, не трогая rice/другие qs.
                    SignalButton {
                        label: "close"
                        danger: true
                        onClicked: Qt.quit()
                    }
                }
            }

            Divider { Layout.fillWidth: true }

            // ---------- body ----------
            RowLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: Tokens.space24

                // column 1: colours + surfaces
                ColumnLayout {
                    Layout.preferredWidth: 520
                    Layout.fillHeight: true
                    spacing: Tokens.space12

                    SectionTitle { text: "material you roles" }

                    GridLayout {
                        Layout.fillWidth: true
                        columns: 4
                        columnSpacing: 10
                        rowSpacing: 10

                        Swatch { name: "primary"; swatchColor: MaterialTheme.primary }
                        Swatch { name: "secondary"; swatchColor: MaterialTheme.secondary }
                        Swatch { name: "tertiary"; swatchColor: MaterialTheme.tertiary }
                        Swatch { name: "error"; swatchColor: MaterialTheme.error }

                        Swatch { name: "primary ctr"; swatchColor: MaterialTheme.primaryContainer }
                        Swatch { name: "secondary ctr"; swatchColor: MaterialTheme.secondaryContainer }
                        Swatch { name: "tertiary ctr"; swatchColor: MaterialTheme.tertiaryContainer }
                        Swatch { name: "error ctr"; swatchColor: MaterialTheme.errorContainer }

                        Swatch { name: "surface lowest"; swatchColor: MaterialTheme.surfaceContainerLowest }
                        Swatch { name: "surface low"; swatchColor: MaterialTheme.surfaceContainerLow }
                        Swatch { name: "surface"; swatchColor: MaterialTheme.surfaceContainer }
                        Swatch { name: "surface high"; swatchColor: MaterialTheme.surfaceContainerHigh }

                        Swatch { name: "surface highest"; swatchColor: MaterialTheme.surfaceContainerHighest }
                        Swatch { name: "outline"; swatchColor: MaterialTheme.outline }
                        Swatch { name: "outline variant"; swatchColor: MaterialTheme.outlineVariant }
                        Swatch { name: "on surface"; swatchColor: MaterialTheme.surfaceInk }
                    }

                    SectionTitle {
                        Layout.topMargin: Tokens.space12
                        text: "surface ladder"
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 6

                        Repeater {
                            model: [
                                { level: 0, name: "0 · lowest", hint: "shell / frame" },
                                { level: 1, name: "1 · low", hint: "sidebar" },
                                { level: 2, name: "2 · container", hint: "bar / dashboard" },
                                { level: 3, name: "3 · high", hint: "cards / rows" },
                                { level: 4, name: "4 · highest", hint: "hover / selected" }
                            ]

                            RowLayout {
                                required property var modelData
                                Layout.fillWidth: true
                                Layout.preferredHeight: 34
                                spacing: 10

                                Lb { text: modelData.name; Layout.preferredWidth: 120 }
                                Rectangle {
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: 26
                                    radius: Tokens.radius6
                                    color: MaterialTheme.surfaceFor(modelData.level)
                                    border.width: modelData.level === 0 ? 1 : 0
                                    border.color: MaterialTheme.outlineVariant
                                }
                                Lb { text: modelData.hint; Layout.preferredWidth: 150; horizontalAlignment: Text.AlignRight }
                            }
                        }
                    }

                    Item { Layout.fillHeight: true }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8
                        Lb { text: "no blur · no scrim · opaque surfaces" }
                        Item { Layout.fillWidth: true }
                        Lb { text: "m3 contrast"; color: MaterialTheme.primary }
                    }
                }

                // column 2: type, radii, spacing, motion
                ColumnLayout {
                    Layout.preferredWidth: 470
                    Layout.fillHeight: true
                    spacing: Tokens.space12

                    SectionTitle { text: "type scale" }

                    TypeRow { sample: "SIGNAL"; family: Tokens.fontDisplay; size: 56; note: "doto · display" }
                    TypeRow { sample: "17:04"; family: Tokens.fontDisplay; size: 40; note: "doto · numerals" }
                    TypeRow { sample: "Overview"; family: Tokens.fontUi; size: 28; note: "space grotesk · title" }
                    TypeRow { sample: "Good afternoon, operator."; family: Tokens.fontUi; size: 20; note: "space grotesk · body" }
                    TypeRow { sample: "frame · geometry · 8 px"; family: Tokens.fontMono; size: 12; note: "space mono · label" }

                    SectionTitle {
                        Layout.topMargin: Tokens.space10
                        text: "radii"
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8
                        Repeater {
                            model: [0, 6, 12, 18, 24, -1]
                            RadiusTile { token: modelData }
                        }
                    }

                    SectionTitle {
                        Layout.topMargin: Tokens.space10
                        text: "spacing · 4 pt grid"
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8
                        Repeater {
                            model: [2, 4, 8, 12, 16, 24, 32, 48]
                            ColumnLayout {
                                required property int modelData
                                Layout.fillWidth: true
                                spacing: 4
                                Rectangle {
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: modelData
                                    radius: 2
                                    color: modelData >= 24 ? MaterialTheme.primary : MaterialTheme.primaryContainer
                                }
                                Lb { text: modelData; horizontalAlignment: Text.AlignHCenter; Layout.fillWidth: true; px: 10 }
                            }
                        }
                    }

                    SectionTitle {
                        Layout.topMargin: Tokens.space10
                        text: "state layers"
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8
                        StateTile { label: "hover"; mode: "hover" }
                        StateTile { label: "focus"; mode: "focus" }
                        StateTile { label: "selected"; mode: "selected" }
                        StateTile { label: "disabled"; mode: "disabled" }
                    }

                    SectionTitle {
                        Layout.topMargin: Tokens.space10
                        text: "motion · emphasized decelerate"
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 12

                        SignalButton {
                            label: root.motionOn ? "BACK" : "RUN"
                            accent: true
                            onClicked: root.motionOn = !root.motionOn
                        }

                        Item {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 40

                            Rectangle {
                                anchors.fill: parent
                                anchors.margins: 8
                                radius: 12
                                color: MaterialTheme.surfaceContainerHigh
                            }

                            Rectangle {
                                id: knob
                                width: 24
                                height: 24
                                radius: 12
                                y: 8
                                x: root.motionOn ? parent.width - width - 8 : 8
                                color: MaterialTheme.primary
                                Behavior on x {
                                    NumberAnimation {
                                        duration: Motion.duration(Motion.normal)
                                        easing.type: Easing.BezierSpline
                                        easing.bezierCurve: Motion.emphasizedDecelerate
                                    }
                                }
                            }
                        }
                    }

                    Item { Layout.fillHeight: true }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8
                        Lb { text: "fast 120 · normal 220 · slow 380" }
                        Item { Layout.fillWidth: true }
                        Lb { text: "no linear"; color: MaterialTheme.tertiary }
                    }
                }

                // column 3: geometry + components
                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    spacing: Tokens.space12

                    SectionTitle { text: "melted geometry" }

                    Item {
                        Layout.fillWidth: true
                        Layout.preferredHeight: Math.min(410, width * 0.62)
                        clip: true

                        Rectangle {
                            anchors.fill: parent
                            color: MaterialTheme.surfaceContainerLow
                        }

                        Item {
                            id: mock
                            anchors.fill: parent
                            anchors.margins: 10

                            readonly property real f: 8
                            readonly property real innerW: width - f * 2
                            readonly property real innerH: height - f * 2
                            readonly property real sideW: Math.min(128, innerW * 0.2)
                            readonly property real barH: 34

                            Rectangle {
                                anchors.fill: parent
                                color: MaterialTheme.surfaceContainerLow
                            }

                            Rectangle {
                                x: mock.f
                                y: mock.f
                                width: mock.innerW
                                height: mock.innerH
                                radius: 12
                                color: MaterialTheme.surfaceContainerLowest
                            }

                            Rectangle {
                                x: mock.f
                                y: mock.f
                                width: mock.sideW
                                height: mock.innerH
                                color: MaterialTheme.surfaceContainerLow
                            }

                            Rectangle {
                                x: mock.f + mock.sideW
                                y: mock.f
                                width: mock.innerW - mock.sideW
                                height: mock.barH
                                color: MaterialTheme.surfaceContainer
                            }

                            Rectangle {
                                x: mock.f + mock.sideW
                                y: mock.f + mock.barH
                                width: Math.min(250, mock.innerW - mock.sideW - 24)
                                height: Math.min(150, mock.innerH - mock.barH - 18)
                                topLeftRadius: 0
                                topRightRadius: 0
                                bottomLeftRadius: 0
                                bottomRightRadius: 12
                                color: MaterialTheme.surfaceContainer
                            }

                            // frame labels / anchors
                            Lb { x: 14; y: 12; text: "frame 8"; color: MaterialTheme.surfaceVariantInk; px: 9 }
                            Lb {
                                x: mock.f + mock.innerW - 100
                                y: mock.f + 9
                                width: 90
                                horizontalAlignment: Text.AlignRight
                                text: "bar 56 · full"
                                color: MaterialTheme.surfaceVariantInk
                                px: 9
                            }
                            Lb { x: mock.f + 10; y: mock.innerH - 30; text: "sidebar"; color: MaterialTheme.surfaceVariantInk; px: 9 }
                            Lb {
                                x: mock.f + mock.sideW + 18
                                y: mock.f + mock.barH + 14
                                text: "dashboard · 0 gap"
                                color: MaterialTheme.surfaceVariantInk
                                px: 9
                            }

                            // sidebar rows
                            Repeater {
                                model: 6
                                Rectangle {
                                    required property int index
                                    x: mock.f + 12
                                    y: mock.f + 26 + index * 24
                                    width: index === 0 ? 46 : 30
                                    height: 8
                                    radius: 4
                                    color: index === 0 ? MaterialTheme.primary : MaterialTheme.surfaceContainerHighest
                                }
                            }

                            // bar pills
                            Row {
                                x: mock.f + mock.sideW + 14
                                y: mock.f + 11
                                spacing: 8
                                Repeater {
                                    model: [18, 10, 10, 22, 12]
                                    Rectangle {
                                        required property int index
                                        required property int modelData
                                        width: modelData
                                        height: 12
                                        radius: 6
                                        color: index === 0 ? MaterialTheme.primary : MaterialTheme.surfaceVariantInk
                                        opacity: index === 0 ? 1 : 0.35
                                    }
                                }
                            }

                            // dashboard content
                            Column {
                                x: mock.f + mock.sideW + 18
                                y: mock.f + mock.barH + 28
                                spacing: 8
                                Num { text: "17:04"; font.pixelSize: 34 }
                                Rectangle { width: 120; height: 4; radius: 2; color: MaterialTheme.primary }
                                Rectangle { width: 88; height: 4; radius: 2; color: MaterialTheme.outlineVariant }
                            }

                            PulseLine {
                                x: mock.f + mock.sideW
                                y: mock.f + mock.barH - 2
                                width: mock.innerW - mock.sideW
                                height: 4
                                bars: [0.3, 0.7, 0.5, 0.9, 0.4, 0.8, 0.2, 0.6]
                                phase: 0.35
                                amplitude: 1.2
                                lineWidth: 1
                            }
                        }
                    }

                    SectionTitle {
                        Layout.topMargin: Tokens.space6
                        text: "components"
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        SignalButton { label: "primary"; accent: true; selected: true }
                        SignalButton { label: "secondary"; selected: true }
                        SignalButton { label: "danger"; danger: true }
                        SignalButton { label: "disabled"; active: false }
                        Item { Layout.fillWidth: true }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Tokens.space16

                        Seg {
                            Layout.preferredWidth: 190
                            Layout.preferredHeight: 8
                            n: 24
                            f: 0.62
                        }

                        Ring {
                            Layout.preferredWidth: 54
                            Layout.preferredHeight: 54
                            f: 0.72
                            n: 28
                            dotSize: 3
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 2
                            Lb { text: "pulse · cava" }
                            PulseLine {
                                Layout.fillWidth: true
                                Layout.preferredHeight: 22
                                bars: [0.2, 0.8, 0.5, 1.0, 0.35, 0.7, 0.4, 0.9]
                                phase: 0.6
                                amplitude: 4
                            }
                        }
                    }

                    Item { Layout.fillHeight: true }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8
                        Lb { text: "attached edges = radius 0" }
                        Item { Layout.fillWidth: true }
                        Lb { text: "free corners = 18"; color: MaterialTheme.tertiary }
                    }
                }
            }

            Divider { Layout.fillWidth: true }

            RowLayout {
                Layout.fillWidth: true
                Layout.preferredHeight: 104
                spacing: Tokens.space12

                PrincipleCard {
                    title: "melted panels"
                    body: "sidebar · bar · dashboard · launcher — flush to frame, radius 0 on attached edges"
                }
                PrincipleCard {
                    title: "dot-matrix"
                    body: "Doto for clocks, metrics and short words; Space Grotesk for UI, Space Mono for labels"
                }
                PrincipleCard {
                    title: "pulse line"
                    body: "one cava stream along the frame or bar; colour follows primary or cover art"
                }
                PrincipleCard {
                    title: "festive layer"
                    body: "snow, garland and accents derived from M3 roles; toggled instantly, zero idle cost"
                }
            }
        }
    }

    // ---------- inline components ----------

    component PrincipleCard: Rectangle {
        id: card
        property string title
        property string body

        Layout.fillWidth: true
        Layout.fillHeight: true
        radius: Tokens.radius12
        color: MaterialTheme.surfaceContainer
        border.width: 1
        border.color: MaterialTheme.outlineVariant

        Rectangle {
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            width: 2
            color: MaterialTheme.primary
            radius: 1
        }

        Column {
            anchors.fill: parent
            anchors.margins: 16
            spacing: 8

            Lb {
                text: card.title
                color: MaterialTheme.primary
                px: Tokens.font11
            }

            Text {
                width: parent.width
                text: card.body
                textFormat: Text.PlainText
                wrapMode: Text.WordWrap
                font.family: Tokens.fontUi
                font.pixelSize: Tokens.font12
                lineHeight: 1.25
                color: MaterialTheme.surfaceInk
            }
        }
    }

    component SectionTitle: Item {
        id: title
        property string text
        implicitHeight: 28
        Layout.fillWidth: true

        Lb {
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            text: title.text
            color: MaterialTheme.surfaceVariantInk
            px: Tokens.font11
        }

        Divider {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            color: MaterialTheme.outlineVariant
        }
    }

    component Swatch: Item {
        id: sw
        property string name
        property color swatchColor
        readonly property color ink: MaterialTheme.inkFor(sw.swatchColor)

        implicitWidth: 118
        implicitHeight: 72

        Rectangle {
            anchors.fill: parent
            radius: Tokens.radius12
            color: sw.swatchColor
            border.width: 1
            border.color: MaterialTheme.alpha(MaterialTheme.outlineVariant, 0.5)
        }

        Column {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.margins: 10
            spacing: 1

            Text {
                width: parent.width
                text: sw.name
                elide: Text.ElideRight
                font.family: Tokens.fontMono
                font.pixelSize: 9
                font.capitalization: Font.AllUppercase
                color: sw.ink
            }
            Text {
                width: parent.width
                text: sw.swatchColor.toString().toUpperCase()
                elide: Text.ElideRight
                font.family: Tokens.fontMono
                font.pixelSize: 9
                color: sw.ink
                opacity: 0.82
            }
        }
    }

    component TypeRow: RowLayout {
        id: typeRow
        property string sample
        property string family
        property int size
        property string note

        Layout.fillWidth: true
        Layout.preferredHeight: Math.max(38, typeRow.size * 1.15)
        spacing: 12

        Text {
            text: typeRow.sample
            font.family: typeRow.family
            font.pixelSize: typeRow.size
            font.weight: typeRow.family === Tokens.fontDisplay ? Font.Black : Font.Normal
            color: MaterialTheme.surfaceInk
            elide: Text.ElideRight
            Layout.fillWidth: true
            verticalAlignment: Text.AlignVCenter
        }

        Lb {
            text: typeRow.note
            Layout.preferredWidth: 150
            horizontalAlignment: Text.AlignRight
        }
    }

    component RadiusTile: ColumnLayout {
        id: tile
        property int token

        Layout.fillWidth: true
        spacing: 6

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 52
            radius: tile.token === -1 ? 26 : tile.token
            color: MaterialTheme.surfaceContainerHigh
            border.width: 1
            border.color: MaterialTheme.outlineVariant

            Rectangle {
                anchors.centerIn: parent
                width: 10
                height: 10
                radius: 5
                color: MaterialTheme.primary
            }
        }

        Lb {
            text: tile.token === -1 ? "pill" : tile.token
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
            px: 10
        }
    }

    component StateTile: ColumnLayout {
        id: stateTile
        property string label
        property string mode

        Layout.fillWidth: true
        spacing: 6

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 56
            radius: Tokens.radius12
            color: MaterialTheme.surfaceContainerHigh
            opacity: stateTile.mode === "disabled" ? 0.38 : 1

            StateLayer {
                anchors.fill: parent
                radius: parent.radius
                hovered: stateTile.mode === "hover"
                focused: stateTile.mode === "focus"
                selected: stateTile.mode === "selected"
                active: stateTile.mode !== "disabled"
            }

            Text {
                anchors.centerIn: parent
                text: stateTile.label
                font.family: Tokens.fontMono
                font.pixelSize: 10
                font.capitalization: Font.AllUppercase
                color: MaterialTheme.surfaceInk
            }
        }

        Lb {
            text: stateTile.mode === "hover" ? "8%"
                : stateTile.mode === "focus" ? "12%"
                : stateTile.mode === "selected" ? "12% primary"
                : "38%"
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
            px: 10
        }
    }

    // состояние демо-движения
    property bool motionOn: false
}
