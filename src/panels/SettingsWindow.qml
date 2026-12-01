import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import "../theme"
import "../components"
import "../services"
import "../settings/schema.js" as Schema

// Настройки SIGNAL: панель выезжает из-под бара, слева — разделы схемы,
// справа — сгенерированные из schema.js строки и менеджер обоев.
PanelWindow {
    id: root

    required property var screenData
    property var layout: null

    readonly property real s: root.layout ? root.layout.scale : 1
    readonly property int f: root.layout ? root.layout.f : 0
    readonly property int barH: root.layout ? root.layout.barHeight : 40
    readonly property int sideInset: (ShellState.sidebarOpen && ShellState.sidebarSide !== "right" && root.layout) ? root.layout.sidebarWidth : 0
    readonly property bool open: ShellState.settingsOpen
    readonly property string group: ShellState.settingsGroup

    property real progress: root.open ? 1 : 0
    property real paneFade: 1
    onGroupChanged: { root.paneFade = 0.35; paneFadeAnim.restart(); }
    NumberAnimation { id: paneFadeAnim; target: root; property: "paneFade"; from: 0.35; to: 1; duration: Motion.duration(Motion.normal); easing.type: Easing.BezierSpline; easing.bezierCurve: Motion.emphasizedDecelerate }
    Behavior on progress {
        NumberAnimation {
            duration: Motion.duration(Motion.normal)
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Motion.emphasizedDecelerate
        }
    }

    function px(value) { return Math.round(value * root.s); }

    screen: root.screenData
    anchors { top: true; left: true }
    margins.top: root.f + root.barH
    margins.left: root.f + root.sideInset
    implicitWidth: root.px(867)
    implicitHeight: root.px(600)
    color: "transparent"
    visible: root.open || root.progress > 0.001
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.namespace: "stylishshell-settings"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    IpcHandler {
        target: "settings"
        function toggle(): void { ShellState.toggleSettings(); }
        function open(): void { ShellState.setSettings(true); }
        function close(): void { ShellState.setSettings(false); }
        function setGroup(id: string): void { ShellState.settingsGroup = id; ShellState.setSettings(true); }
        function set(key: string, value: string): void {
            const entry = Schema.entry(key);
            if (!entry) return;
            if (entry.type === "bool") Settings.set(key, value === "true" || value === "1" || value === "on");
            else if (entry.type === "int" || entry.type === "float") Settings.set(key, Number(value));
            else Settings.set(key, value);
        }
        function reset(group: string): void { Settings.resetGroup(group); }
    }

    Rectangle {
        id: panel
        anchors.fill: parent
        topLeftRadius: 0
        topRightRadius: 0
        bottomLeftRadius: Tokens.radius18
        bottomRightRadius: Tokens.radius18
        color: MaterialTheme.surfaceContainer
        clip: true
        y: (1 - root.progress) * -height

        Row {
            anchors.fill: parent

            // ---- nav ----
            Rectangle {
                width: root.px(190)
                height: parent.height
                color: MaterialTheme.surfaceContainerLow

                Column {
                    anchors.fill: parent
                    anchors.margins: root.px(14)
                    spacing: root.px(4)

                    Row {
                        spacing: root.px(8)
                        leftPadding: root.px(6)
                        topPadding: root.px(6)
                        bottomPadding: root.px(10)

                        Symbol { anchors.verticalCenter: parent.verticalCenter; text: "tune"; px: root.px(16); color: MaterialTheme.primary }
                        Lb { anchors.verticalCenter: parent.verticalCenter; text: "settings"; color: MaterialTheme.primary; px: root.px(10) }
                    }

                    Repeater {
                        model: Schema.groups

                        Rectangle {
                            required property var modelData
                            width: parent.width
                            height: root.px(38)
                            radius: Tokens.radius12
                            color: root.group === modelData.id ? MaterialTheme.secondaryContainer
                                : navHover.hovered ? MaterialTheme.surfaceContainerHigh : "transparent"
                            Behavior on color { ColorAnimation { duration: Motion.duration(Motion.fast) } }

                            Row {
                                anchors.fill: parent
                                anchors.leftMargin: root.px(10)
                                anchors.rightMargin: root.px(8)
                                spacing: root.px(9)

                                Symbol {
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: modelData.glyph
                                    px: root.px(16)
                                    color: root.group === modelData.id ? MaterialTheme.secondaryContainerInk : MaterialTheme.surfaceVariantInk
                                }
                                Text {
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: modelData.label
                                    font.family: Tokens.fontUi
                                    font.pixelSize: root.px(12)
                                    font.weight: Font.Medium
                                    color: root.group === modelData.id ? MaterialTheme.secondaryContainerInk : MaterialTheme.surfaceInk
                                }
                            }

                            HoverHandler { id: navHover; cursorShape: Qt.PointingHandCursor }
                            TapHandler { onTapped: ShellState.settingsGroup = modelData.id }
                        }
                    }

                    Item { width: 1; height: root.px(6) }

                }
            }

            // ---- content ----
            Item {
                width: parent.width - root.px(190)
                height: parent.height

                Column {
                    id: header
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.margins: root.px(20)
                    spacing: root.px(10)

                    Row {
                        width: parent.width
                        spacing: root.px(8)

                        Column {
                            width: parent.width - (reset.visible ? reset.width : 0) - root.px(16)
                            spacing: root.px(2)
                            Text {
                                text: {
                                    const found = Schema.groups.find(g => g.id === root.group);
                                    return found ? found.label : root.group;
                                }
                                font.family: Tokens.fontUi
                                font.pixelSize: root.px(20)
                                font.weight: Font.DemiBold
                                color: MaterialTheme.surfaceInk
                            }
                        }

                        Rectangle {
                            id: reset
                            visible: root.group !== "wallpaper" && root.group !== "keybinds"
                            width: resetRow.implicitWidth + root.px(18)
                            height: root.px(30)
                            radius: height / 2
                            color: resetHover.hovered ? MaterialTheme.surfaceContainerHigh : "transparent"
                            border.width: 1
                            border.color: MaterialTheme.outlineVariant

                            Row {
                                id: resetRow
                                anchors.centerIn: parent
                                spacing: root.px(5)
                                Symbol { anchors.verticalCenter: parent.verticalCenter; text: root.group === "system" ? "refresh" : "restart_alt"; px: root.px(13); color: MaterialTheme.surfaceVariantInk }
                                Lb { anchors.verticalCenter: parent.verticalCenter; text: root.group === "system" ? "refresh" : "reset"; px: root.px(8) }
                            }
                            HoverHandler { id: resetHover; cursorShape: Qt.PointingHandCursor }
                            TapHandler { onTapped: { if (root.group === "system") SystemInfo.refresh(); else if (root.group !== "wallpaper" && root.group !== "keybinds") Settings.resetGroup(root.group); } }
                        }

                    }

                    Rectangle { width: parent.width; height: 1; color: MaterialTheme.outlineVariant; opacity: 0.6 }
                }

                // schema groups
                Flickable {
                    visible: root.group !== "wallpaper" && root.group !== "system" && root.group !== "keybinds"
                    opacity: root.paneFade
                    anchors.top: header.bottom
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    anchors.topMargin: root.px(4)
                    anchors.leftMargin: root.px(20)
                    anchors.rightMargin: root.px(20)
                    contentHeight: rows.implicitHeight
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds

                    Column {
                        id: rows
                        width: parent.width
                        spacing: 0

                        Repeater {
                            model: Settings.forGroup(root.group)

                            Column {
                                id: row
                                required property var modelData
                                required property int index

                                width: rows.width
                                height: implicitHeight
                                topPadding: root.px(13)
                                bottomPadding: root.px(13)
                                spacing: root.px(7)

                                Row {
                                    width: parent.width
                                    spacing: root.px(12)

                                    Column {
                                        width: {
                                            const right = row.modelData.type === "bool" ? root.px(60)
                                                : row.modelData.type === "enum" ? 0
                                                : row.modelData.type === "color" ? root.px(208)
                                                : root.px(152);
                                            return parent.width - right;
                                        }
                                        spacing: root.px(2)
                                        Text {
                                            text: row.modelData.label
                                            font.family: Tokens.fontUi
                                            font.pixelSize: root.px(13)
                                            font.weight: Font.Medium
                                            color: MaterialTheme.surfaceInk
                                        }
                                        Lb {
                                            visible: text.length > 0
                                            width: parent.width
                                            text: row.modelData.hint || ""
                                            px: root.px(8)
                                            wrapMode: Text.WordWrap
                                        }
                                    }

                                    SwitchItem {
                                        visible: row.modelData.type === "bool"
                                        anchors.verticalCenter: parent.verticalCenter
                                        on: Settings.get(row.modelData.key)
                                        onToggled: Settings.set(row.modelData.key, !Settings.get(row.modelData.key))
                                    }

                                    AccentField {
                                        visible: row.modelData.type === "color"
                                        anchors.verticalCenter: parent.verticalCenter
                                        value: Settings.get(row.modelData.key)
                                        onApplied: (v) => Settings.set(row.modelData.key, v)
                                    }

                                    Stepper {
                                        visible: row.modelData.type === "int" || row.modelData.type === "float"
                                        anchors.verticalCenter: parent.verticalCenter
                                        value: Settings.get(row.modelData.key)
                                        unit: row.modelData.unit || ""
                                        canDec: Settings.get(row.modelData.key) > row.modelData.min
                                        canInc: Settings.get(row.modelData.key) < row.modelData.max
                                        onDec: Settings.set(row.modelData.key, Settings.get(row.modelData.key) - row.modelData.step)
                                        onInc: Settings.set(row.modelData.key, Settings.get(row.modelData.key) + row.modelData.step)
                                    }
                                }

                                Flow {
                                    visible: row.modelData.type === "enum"
                                    width: parent.width
                                    spacing: root.px(6)
                                    height: implicitHeight

                                    Repeater {
                                        model: row.modelData.type === "enum" ? row.modelData.values : []

                                        Rectangle {
                                            required property var modelData
                                            width: chipLabel.implicitWidth + root.px(22)
                                            height: root.px(30)
                                            radius: height / 2
                                            color: Settings.get(row.modelData.key) === modelData
                                                ? MaterialTheme.primaryContainer
                                                : chipHover.hovered ? MaterialTheme.surfaceContainerHighest : MaterialTheme.surfaceContainerHigh
                                            border.width: 1
                                            border.color: Settings.get(row.modelData.key) === modelData
                                                ? MaterialTheme.primary
                                                : MaterialTheme.outlineVariant
                                            Behavior on color { ColorAnimation { duration: Motion.duration(Motion.fast) } }

                                            Lb {
                                                id: chipLabel
                                                anchors.centerIn: parent
                                                text: Settings.labelFor(row.modelData.key, modelData)
                                                px: root.px(8)
                                                color: Settings.get(row.modelData.key) === modelData
                                                    ? MaterialTheme.primaryContainerInk
                                                    : MaterialTheme.surfaceVariantInk
                                            }

                                            HoverHandler { id: chipHover; cursorShape: Qt.PointingHandCursor }
                                            TapHandler { onTapped: Settings.set(row.modelData.key, modelData) }
                                        }
                                    }
                                }

                                Rectangle {
                                    width: parent.width
                                    height: 1
                                    color: MaterialTheme.outlineVariant
                                    opacity: row.index < Settings.forGroup(root.group).length - 1 ? 0.5 : 0
                                }
                            }
                        }
                    }
                }

                // wallpaper manager
                Item {
                    id: wallpaperPane
                    visible: root.group === "wallpaper"
                    opacity: root.paneFade
                    anchors.top: header.bottom
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    anchors.topMargin: root.px(4)
                    anchors.leftMargin: root.px(20)
                    anchors.rightMargin: root.px(20)
                    anchors.bottomMargin: root.px(16)

                    Column {
                        anchors.fill: parent
                        spacing: root.px(10)

                        Row {
                            width: parent.width
                            spacing: root.px(8)

                            Lb {
                                anchors.verticalCenter: parent.verticalCenter
                                width: parent.width - randomBtn.width - openBtn.width - root.px(16)
                                text: Wallpaper.list.length + " wallpapers · " + Wallpaper.fileName(Wallpaper.current)
                                elide: Text.ElideMiddle
                                px: root.px(9)
                            }

                            RectChip {
                                id: pickerBtn
                                label: "picker"
                                glyph: "wallpaper"
                                onClicked: ShellState.setWallpaperOpen(true)
                            }
                            RectChip {
                                id: openBtn
                                label: "refresh"
                                glyph: "refresh"
                                onClicked: Wallpaper.refresh()
                            }
                            RectChip {
                                id: randomBtn
                                label: "random"
                                glyph: "shuffle"
                                accent: true
                                onClicked: Wallpaper.random()
                            }
                        }

                        Column {
                            width: parent.width
                            spacing: root.px(6)

                            Lb { text: "transition"; px: root.px(8) }

                            Flow {
                                width: parent.width
                                height: implicitHeight
                                spacing: root.px(6)
                                Repeater {
                                    model: Schema.entry("wallpaper.transition").values
                                    Rectangle {
                                        required property string modelData
                                        width: transLabel.implicitWidth + root.px(18)
                                        height: root.px(26)
                                        radius: height / 2
                                        color: Settings.get("wallpaper.transition") === modelData
                                            ? MaterialTheme.primaryContainer
                                            : transHover.hovered ? MaterialTheme.surfaceContainerHighest : MaterialTheme.surfaceContainerHigh
                                        border.width: 1
                                        border.color: Settings.get("wallpaper.transition") === modelData
                                            ? MaterialTheme.primary : MaterialTheme.outlineVariant

                                        Lb {
                                            id: transLabel
                                            anchors.centerIn: parent
                                            text: modelData
                                            px: root.px(8)
                                            color: Settings.get("wallpaper.transition") === modelData
                                                ? MaterialTheme.primaryContainerInk : MaterialTheme.surfaceVariantInk
                                        }
                                        HoverHandler { id: transHover; cursorShape: Qt.PointingHandCursor }
                                        TapHandler { onTapped: Settings.set("wallpaper.transition", modelData) }
                                    }
                                }
                            }
                        }

                        Row {
                            width: parent.width
                            spacing: root.px(14)

                            Lb { anchors.verticalCenter: parent.verticalCenter; text: "fps"; px: root.px(8) }
                            Stepper {
                                anchors.verticalCenter: parent.verticalCenter
                                value: Settings.get("wallpaper.fps")
                                unit: "fps"
                                canDec: Settings.get("wallpaper.fps") > 60
                                canInc: Settings.get("wallpaper.fps") < 240
                                onDec: Settings.set("wallpaper.fps", Settings.get("wallpaper.fps") - 30)
                                onInc: Settings.set("wallpaper.fps", Settings.get("wallpaper.fps") + 30)
                            }

                            Lb { anchors.verticalCenter: parent.verticalCenter; text: "duration"; px: root.px(8) }
                            Stepper {
                                anchors.verticalCenter: parent.verticalCenter
                                value: Settings.get("wallpaper.duration")
                                unit: "s"
                                canDec: Settings.get("wallpaper.duration") > 0.3
                                canInc: Settings.get("wallpaper.duration") < 2.5
                                onDec: Settings.set("wallpaper.duration", Settings.get("wallpaper.duration") - 0.1)
                                onInc: Settings.set("wallpaper.duration", Settings.get("wallpaper.duration") + 0.1)
                            }
                        }

                        GridView {
                            id: grid
                            width: parent.width
                            height: parent.height - root.px(200)
                            cellWidth: Math.floor(width / 3)
                            cellHeight: Math.round(cellWidth * 0.68)
                            flow: GridView.FlowLeftToRight
                            clip: true
                            boundsBehavior: Flickable.StopAtBounds
                            model: Wallpaper.list

                            delegate: Item {
                                id: cell
                                required property string modelData
                                width: grid.cellWidth
                                height: grid.cellHeight

                                readonly property bool active: modelData === Wallpaper.current
                                readonly property int pad: root.px(5)

                                Rectangle {
                                    id: tile
                                    anchors.fill: parent
                                    anchors.margins: cell.pad
                                    radius: Tokens.radius12
                                    color: MaterialTheme.surfaceContainerHighest
                                    border.width: cell.active ? 2 : 1
                                    border.color: cell.active ? MaterialTheme.primary
                                        : tileHover.hovered ? MaterialTheme.outline : MaterialTheme.outlineVariant
                                    clip: true

                                    Image {
                                        anchors.fill: parent
                                        source: "file://" + modelData
                                        sourceSize.width: Math.max(64, Math.round(tile.width * 1.5))
                                        sourceSize.height: Math.max(64, Math.round(tile.height * 1.5))
                                        fillMode: Image.PreserveAspectCrop
                                        asynchronous: true
                                        cache: true
                                    }

                                    Rectangle {
                                        visible: cell.active
                                        anchors.right: parent.right
                                        anchors.top: parent.top
                                        anchors.margins: root.px(6)
                                        width: root.px(22)
                                        height: width
                                        radius: width / 2
                                        color: MaterialTheme.primary
                                        Symbol { anchors.centerIn: parent; text: "check"; px: root.px(13); color: MaterialTheme.primaryInk }
                                    }
                                }

                                HoverHandler { id: tileHover; cursorShape: Qt.PointingHandCursor }
                                TapHandler { onTapped: Wallpaper.apply(modelData) }
                            }
                        }
                    }

                    Lb {
                        anchors.left: parent.left
                        anchors.bottom: parent.bottom
                        text: Wallpaper.error.length > 0 ? Wallpaper.error : Wallpaper.dir
                        color: Wallpaper.error.length > 0 ? MaterialTheme.error : MaterialTheme.surfaceVariantInk
                        px: root.px(8)
                    }
                }

                // system information (gui fastfetch)
                Item {
                    id: systemPane
                    visible: root.group === "system"
                    opacity: root.paneFade
                    anchors.top: header.bottom
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    anchors.topMargin: root.px(4)
                    anchors.leftMargin: root.px(20)
                    anchors.rightMargin: root.px(20)
                    anchors.bottomMargin: root.px(16)

                    Flickable {
                        anchors.fill: parent
                        contentHeight: systemRows.implicitHeight
                        clip: true
                        boundsBehavior: Flickable.StopAtBounds

                        Column {
                            id: systemRows
                            width: parent.width
                            spacing: 0

                            Repeater {
                                model: SystemInfo.rows.concat([
                                    { key: "resolution", label: "display", glyph: "monitor" },
                                    { key: "theme", label: "theme", glyph: "palette" }
                                ])

                                Column {
                                    id: sysRow
                                    required property var modelData
                                    required property int index
                                    width: systemRows.width
                                    height: implicitHeight
                                    topPadding: root.px(9)
                                    bottomPadding: root.px(9)
                                    spacing: 0

                                    Row {
                                        width: parent.width
                                        spacing: root.px(8)
                                        Symbol {
                                            width: root.px(22)
                                            anchors.verticalCenter: parent.verticalCenter
                                            text: sysRow.modelData.glyph
                                            px: root.px(16)
                                            color: MaterialTheme.primary
                                        }
                                        Lb {
                                            width: root.px(150)
                                            anchors.verticalCenter: parent.verticalCenter
                                            text: sysRow.modelData.label
                                            px: root.px(9)
                                            color: MaterialTheme.surfaceVariantInk
                                        }
                                        Text {
                                            width: parent.width - root.px(180)
                                            anchors.verticalCenter: parent.verticalCenter
                                            text: SystemInfo.value(sysRow.modelData.key)
                                            elide: Text.ElideRight
                                            font.family: Tokens.fontUi
                                            font.pixelSize: root.px(12)
                                            color: MaterialTheme.surfaceInk
                                        }
                                    }

                                    Rectangle {
                                        width: parent.width
                                        height: 1
                                        color: MaterialTheme.outlineVariant
                                        opacity: sysRow.index < SystemInfo.rows.length + 1 ? 0.45 : 0
                                    }
                                }
                            }
                        }
                    }
                }

                // keybinds (runtime IPC snippets)
                Item {
                    id: keybindsPane
                    visible: root.group === "keybinds"
                    opacity: root.paneFade
                    anchors.top: header.bottom
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    anchors.topMargin: root.px(4)
                    anchors.leftMargin: root.px(20)
                    anchors.rightMargin: root.px(20)
                    anchors.bottomMargin: root.px(16)

                    readonly property var binds: [
                        { label: "Launcher", keys: ["Super + R", "Alt + Space"] },
                        { label: "Emoji picker", keys: ["Super + ."] },
                        { label: "Clipboard", keys: ["Super + V"] },
                        { label: "Sidebar", keys: ["Super + A"] },
                        { label: "Overview", keys: ["Super + 0"] },
                        { label: "Settings", keys: ["Super + U"] },
                        { label: "Wallpapers", keys: ["Super + W"] },
                        { label: "Lock screen", keys: ["Super + L"] },
                        { label: "Game overlay", keys: ["Super + Shift + G"] },
                        { label: "Workspaces 1–9", keys: ["Super + wheel"] },
                        { label: "Cheat sheet", keys: ["Super + /"] },
                        { label: "Function row", keys: ["F1 … F12"] },
                        { label: "Close panes", keys: ["Esc"] }
                    ]

                    Flickable {
                        anchors.fill: parent
                        contentHeight: bindsColumn.implicitHeight
                        clip: true
                        boundsBehavior: Flickable.StopAtBounds

                        Column {
                            id: bindsColumn
                            width: parent.width
                            spacing: 0

                            Repeater {
                                model: keybindsPane.binds

                                Column {
                                    id: bindRow
                                    required property var modelData
                                    required property int index
                                    width: bindsColumn.width
                                    height: implicitHeight
                                    topPadding: root.px(9)
                                    bottomPadding: root.px(9)
                                    spacing: 0

                                    Row {
                                        width: parent.width
                                        spacing: root.px(8)
                                        Symbol { width: root.px(22); anchors.verticalCenter: parent.verticalCenter; text: "keyboard"; px: root.px(15); color: MaterialTheme.primary }
                                        Lb {
                                            width: root.px(200)
                                            anchors.verticalCenter: parent.verticalCenter
                                            text: bindRow.modelData.label
                                            px: root.px(9)
                                            color: MaterialTheme.surfaceInk
                                        }
                                        Row {
                                            width: parent.width - root.px(230)
                                            spacing: root.px(6)
                                            Repeater {
                                                model: bindRow.modelData.keys
                                                Rectangle {
                                                    required property string modelData
                                                    width: keyLabel.implicitWidth + root.px(16)
                                                    height: root.px(26)
                                                    radius: Tokens.radius6
                                                    color: MaterialTheme.surfaceContainerHigh
                                                    border.width: 1
                                                    border.color: MaterialTheme.outlineVariant
                                                    Lb {
                                                        id: keyLabel
                                                        anchors.centerIn: parent
                                                        text: modelData
                                                        px: root.px(8)
                                                        color: MaterialTheme.surfaceVariantInk
                                                    }
                                                }
                                            }
                                        }
                                    }

                                    Rectangle {
                                        width: parent.width
                                        height: 1
                                        color: MaterialTheme.outlineVariant
                                        opacity: bindRow.index < keybindsPane.binds.length - 1 ? 0.45 : 0
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    // ---- inline controls ----

    component RectChip: Rectangle {
        id: chip
        property string label: ""
        property string glyph: ""
        property bool accent: false
        signal clicked()

        width: chipRow.implicitWidth + root.px(20)
        height: root.px(30)
        radius: height / 2
        color: chip.accent ? MaterialTheme.primaryContainer
            : chipHover.hovered ? MaterialTheme.surfaceContainerHighest : MaterialTheme.surfaceContainerHigh
        Behavior on color { ColorAnimation { duration: Motion.duration(Motion.fast) } }
        border.width: 1
        border.color: chip.accent ? MaterialTheme.primary : MaterialTheme.outlineVariant

        Row {
            id: chipRow
            anchors.centerIn: parent
            spacing: root.px(5)
            Symbol {
                anchors.verticalCenter: parent.verticalCenter
                text: chip.glyph
                px: root.px(13)
                color: chip.accent ? MaterialTheme.primaryContainerInk : MaterialTheme.surfaceVariantInk
            }
            Lb {
                anchors.verticalCenter: parent.verticalCenter
                text: chip.label
                px: root.px(8)
                color: chip.accent ? MaterialTheme.primaryContainerInk : MaterialTheme.surfaceVariantInk
            }
        }

        HoverHandler { id: chipHover; cursorShape: Qt.PointingHandCursor }
        TapHandler { onTapped: chip.clicked() }
    }

    component SwitchItem: Rectangle {
        id: sw
        property bool on: false
        signal toggled()

        width: root.px(46)
        height: root.px(26)
        radius: height / 2
        color: sw.on ? MaterialTheme.primary : MaterialTheme.surfaceContainerHighest
        border.width: 1
        border.color: sw.on ? MaterialTheme.primary : MaterialTheme.outlineVariant
        Behavior on color { ColorAnimation { duration: Motion.duration(Motion.fast) } }

        Rectangle {
            width: root.px(18)
            height: width
            radius: width / 2
            y: (sw.height - height) / 2
            x: sw.on ? sw.width - width - root.px(4) : root.px(4)
            color: sw.on ? MaterialTheme.primaryInk : MaterialTheme.surfaceVariantInk
            Behavior on color { ColorAnimation { duration: Motion.duration(Motion.fast) } }
            Behavior on x { NumberAnimation { duration: Motion.duration(Motion.fast); easing.type: Easing.BezierSpline; easing.bezierCurve: Motion.emphasizedDecelerate } }
        }

        HoverHandler { cursorShape: Qt.PointingHandCursor }
        TapHandler { onTapped: sw.toggled() }
    }

    component Stepper: Row {
        id: step
        property real value: 0
        property string unit: ""
        property bool canDec: true
        property bool canInc: true
        signal dec()
        signal inc()

        spacing: root.px(4)

        Rectangle {
            width: root.px(28); height: width; radius: Tokens.radius6
            color: step.canDec ? (minusHover.hovered ? MaterialTheme.surfaceContainerHighest : MaterialTheme.surfaceContainerHigh) : "transparent"
            border.width: step.canDec ? 1 : 0
            border.color: MaterialTheme.outlineVariant
            opacity: step.canDec ? 1 : 0.4
            Symbol { anchors.centerIn: parent; text: "remove"; px: root.px(14); color: MaterialTheme.surfaceVariantInk }
            HoverHandler { id: minusHover; cursorShape: Qt.PointingHandCursor }
            TapHandler { onTapped: if (step.canDec) step.dec() }
        }

        Rectangle {
            width: root.px(70); height: root.px(28); radius: Tokens.radius6
            color: MaterialTheme.surfaceContainerLow

            Text {
                anchors.centerIn: parent
                text: {
                    const v = Math.abs(step.value % 1) > 0.001 ? step.value.toFixed(2) : String(Math.round(step.value));
                    return v + (step.unit === "x" ? "x" : step.unit ? " " + step.unit : "");
                }
                font.family: Tokens.fontMono
                font.pixelSize: root.px(12)
                color: MaterialTheme.surfaceInk
            }
        }

        Rectangle {
            width: root.px(28); height: width; radius: Tokens.radius6
            color: step.canInc ? (plusHover.hovered ? MaterialTheme.surfaceContainerHighest : MaterialTheme.surfaceContainerHigh) : "transparent"
            border.width: step.canInc ? 1 : 0
            border.color: MaterialTheme.outlineVariant
            opacity: step.canInc ? 1 : 0.4
            Symbol { anchors.centerIn: parent; text: "add"; px: root.px(14); color: MaterialTheme.surfaceVariantInk }
            HoverHandler { id: plusHover; cursorShape: Qt.PointingHandCursor }
            TapHandler { onTapped: if (step.canInc) step.inc() }
        }
    }
}
