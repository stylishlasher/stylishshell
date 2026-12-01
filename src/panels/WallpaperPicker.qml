import QtQuick
import Quickshell
import Quickshell.Wayland
import "../theme"
import "../components"
import "../services"

// Выбор обоев в духе DSH: карусель с большим превью в центре,
// соседние карточки уже, поиск и вкладки All/Pictures/Live.
PanelWindow {
    id: root

    required property var screenData
    property var layout: null

    readonly property real s: root.layout ? root.layout.scale : 1
    readonly property bool open: ShellState.wallpaperOpen
    readonly property var shown: Wallpapers.shown
    readonly property int gap: root.px(10)
    readonly property real heroW: Math.min(width * 0.5, carH * 1.62)
    readonly property real sideW: heroW * 0.34
    readonly property real stripW: Math.max(root.px(40), heroW * 0.12)
    readonly property real carH: Math.min(height * 0.52, root.px(520))

    function px(value) { return Math.round(value * root.s); }
    function lerp(f, a, b) { return a + (b - a) * f; }
    function ease(p) { return 1 - Math.pow(1 - Math.max(0, Math.min(1, p)), 4); }

    property real progress: root.open ? 1 : 0
    Behavior on progress { NumberAnimation { duration: Motion.duration(Motion.normal); easing.type: Easing.BezierSpline; easing.bezierCurve: Motion.emphasizedDecelerate } }

    property int sel: 0
    property real pos: 0
    property bool snap: true
    Behavior on pos { enabled: !root.snap; NumberAnimation { duration: Motion.duration(Motion.normal); easing.type: Easing.OutQuint } }

    function centerOnCurrent() {
        root.sel = Wallpapers.currentIndex();
        root.snap = true;
        root.pos = root.sel;
        root.snap = false;
    }

    function go(index) {
        if (root.shown.length === 0) { root.sel = 0; return; }
        root.sel = Math.max(0, Math.min(root.shown.length - 1, index));
        root.pos = root.sel;
    }

    function applySelected() {
        const item = root.shown[root.sel];
        if (!item) return;
        Wallpapers.apply(item.path);
        ShellState.setWallpaperOpen(false);
    }

    screen: root.screenData
    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    visible: root.open || root.progress > 0.001
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "stylishshell-wallpapers"
    focusable: root.open
    WlrLayershell.keyboardFocus: root.open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    Connections {
        target: ShellState
        function onWallpaperOpenChanged() {
            if (!ShellState.wallpaperOpen) return;
            Wallpapers.refresh();
            root.centerOnCurrent();
            Qt.callLater(focusScope.forceActiveFocus);
            Qt.callLater(search.forceActiveFocus);
        }
    }

    // фон: текущие (прошлые) обои, без рабочего стола и окон за ним
    Image {
        anchors.fill: parent
        source: Wallpaper.current ? "file://" + Wallpaper.current : ""
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        cache: true
        smooth: true
    }
    Rectangle {
        anchors.fill: parent
        color: MaterialTheme.alpha(MaterialTheme.surface, 0.55 * root.progress)
    }

    // scrim: click outside closes
    Rectangle {
        anchors.fill: parent
        color: Qt.rgba(0, 0, 0, 0.45 * root.progress)
        MouseArea {
            anchors.fill: parent
            onClicked: ShellState.setWallpaperOpen(false)
            onWheel: (event) => {
                const delta = event.angleDelta.y !== 0 ? event.angleDelta.y : event.angleDelta.x;
                root.go(root.sel + (delta < 0 ? 1 : -1));
            }
        }
    }

    FocusScope {
        id: focusScope
        anchors.fill: parent
        focus: true
        opacity: root.progress

        Keys.onEscapePressed: ShellState.setWallpaperOpen(false)
        Keys.onReturnPressed: root.applySelected()
        Keys.onEnterPressed: root.applySelected()
        Keys.onLeftPressed: root.go(root.sel - 1)
        Keys.onRightPressed: root.go(root.sel + 1)

        Column {
            anchors.fill: parent
            anchors.margins: root.px(40)
            spacing: root.px(14)

            // header
            Row {
                width: parent.width
                spacing: root.px(10)

                Rectangle {
                    width: root.px(300)
                    height: root.px(40)
                    radius: height / 2
                    color: MaterialTheme.surfaceContainer
                    border.width: 1
                    border.color: search.activeFocus ? MaterialTheme.primary : MaterialTheme.outlineVariant

                    Symbol { id: searchIcon; anchors.left: parent.left; anchors.leftMargin: root.px(14); anchors.verticalCenter: parent.verticalCenter; text: "search"; px: root.px(17); color: MaterialTheme.surfaceVariantInk }
                    TextInput {
                        id: search
                        anchors.left: searchIcon.right
                        anchors.right: parent.right
                        anchors.leftMargin: root.px(9)
                        anchors.rightMargin: root.px(12)
                        anchors.verticalCenter: parent.verticalCenter
                        text: Wallpapers.query
                        activeFocusOnPress: true
                        selectByMouse: true
                        font.family: Tokens.fontUi
                        font.pixelSize: root.px(13)
                        color: MaterialTheme.surfaceInk
                        selectionColor: MaterialTheme.primary
                        selectedTextColor: MaterialTheme.surface
                        onTextChanged: { Wallpapers.query = text; root.go(0); }
                        onAccepted: root.applySelected()
                        Keys.onEscapePressed: (event) => { ShellState.setWallpaperOpen(false); event.accepted = true }
                        Keys.onUpPressed: (event) => { root.go(root.sel - 1); event.accepted = true }
                        Keys.onDownPressed: (event) => { root.go(root.sel + 1); event.accepted = true }
                    }
                    Text {
                        anchors.left: searchIcon.right
                        anchors.leftMargin: root.px(9)
                        anchors.verticalCenter: parent.verticalCenter
                        visible: search.text.length === 0
                        text: "search wallpapers"
                        font.family: Tokens.fontUi
                        font.pixelSize: root.px(13)
                        color: MaterialTheme.surfaceVariantInk
                    }
                }

                Row {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: root.px(6)

                    Repeater {
                        model: [{ id: "all", label: "all" }, { id: "pics", label: "pictures" }, { id: "live", label: "live" }]
                        Rectangle {
                            required property var modelData
                            width: tabLabel.implicitWidth + root.px(22)
                            height: root.px(30)
                            radius: height / 2
                            color: Wallpapers.kind === modelData.id ? MaterialTheme.primaryContainer
                                : tabHover.hovered ? MaterialTheme.surfaceContainerHighest : MaterialTheme.surfaceContainer
                            border.width: 1
                            border.color: Wallpapers.kind === modelData.id ? MaterialTheme.primary : MaterialTheme.outlineVariant
                            Behavior on color { ColorAnimation { duration: Motion.duration(Motion.fast) } }
                            Lb {
                                id: tabLabel
                                anchors.centerIn: parent
                                text: modelData.label
                                px: root.px(8)
                                color: Wallpapers.kind === modelData.id ? MaterialTheme.primaryContainerInk : MaterialTheme.surfaceVariantInk
                            }
                            HoverHandler { id: tabHover; cursorShape: Qt.PointingHandCursor }
                            TapHandler { onTapped: { Wallpapers.kind = modelData.id; root.go(0); } }
                        }
                    }
                }

                Item { width: Math.max(0, parent.width - root.px(700)); height: 1 }

                Lb {
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.shown.length + " walls"
                    px: root.px(9)
                    color: MaterialTheme.surfaceVariantInk
                }

            }

            // carousel
            Item {
                id: car
                width: parent.width
                height: root.carH
                clip: false

                function anchorC(a) {
                    if (a <= 0) return 0;
                    const c1 = root.heroW / 2 + root.gap + root.sideW / 2;
                    if (a <= 1) return c1;
                    return c1 + root.sideW / 2 + root.gap + root.stripW / 2 + (a - 2) * (root.stripW + root.gap);
                }
                function anchorW(a) { return a <= 0 ? root.heroW : (a <= 1 ? root.sideW : root.stripW); }
                function cx(d) {
                    const ad = Math.abs(d), a = Math.floor(ad), f = ad - a;
                    return (d < 0 ? -1 : 1) * root.lerp(f, car.anchorC(a), car.anchorC(a + 1));
                }
                function cw(d) {
                    const ad = Math.abs(d), a = Math.floor(ad), f = ad - a;
                    return root.lerp(f, car.anchorW(a), car.anchorW(a + 1));
                }
                function chh(d) { return root.carH * (1 - 0.1 * Math.min(1, Math.abs(d)) - 0.03 * Math.max(0, Math.min(3, Math.abs(d) - 1))); }

                readonly property int base: Math.round(root.pos)

                Repeater {
                    model: 9

                    Item {
                        id: slot
                        required property int index
                        readonly property int idx: car.base + index - 4
                        readonly property var item: (idx >= 0 && idx < root.shown.length) ? root.shown[idx] : null
                        readonly property real d: idx - root.pos
                        readonly property bool hero: Math.abs(d) < 0.5
                        readonly property bool current: idx === root.sel

                        width: car.cw(d)
                        height: car.chh(d)
                        x: car.width / 2 + car.cx(d) - width / 2
                        y: (car.height - height) / 2
                        z: hero ? 10 : 1
                        opacity: item ? (1 - root.ease((Math.abs(d) - 3.6) / 1.2)) : 0
                        visible: item && Math.abs(d) < 4.8

                        Rectangle {
                            anchors.fill: parent
                            radius: Tokens.radius18
                            color: MaterialTheme.surfaceContainerHigh
                            border.width: slot.current ? 2 : 1
                            border.color: slot.current ? MaterialTheme.primary : MaterialTheme.outlineVariant
                            clip: true

                            Image {
                                anchors.fill: parent
                                source: slot.item ? "file://" + (slot.hero ? (slot.item.path || slot.item.thumb) : (slot.item.thumb || slot.item.path)) : ""
                                sourceSize.width: slot.hero ? root.px(800) : root.px(260)
                                sourceSize.height: slot.hero ? root.px(500) : root.px(170)
                                fillMode: Image.PreserveAspectCrop
                                asynchronous: true
                                cache: true
                                smooth: true
                            }

                            Rectangle {
                                visible: slot.hero && slot.item
                                anchors.left: parent.left
                                anchors.right: parent.right
                                anchors.bottom: parent.bottom
                                height: root.px(66)
                                gradient: Gradient {
                                    GradientStop { position: 0; color: "transparent" }
                                    GradientStop { position: 1; color: MaterialTheme.alpha(MaterialTheme.surface, 0.85) }
                                }

                                Column {
                                    anchors.left: parent.left
                                    anchors.right: parent.right
                                    anchors.bottom: parent.bottom
                                    anchors.margins: root.px(14)
                                    spacing: root.px(2)
                                    Text {
                                        text: slot.item ? slot.item.name : ""
                                        font.family: Tokens.fontUi
                                        font.pixelSize: root.px(15)
                                        font.weight: Font.DemiBold
                                        color: MaterialTheme.surfaceInk
                                        elide: Text.ElideRight
                                    }
                                    Lb {
                                        text: slot.item ? (slot.item.live ? "live wallpaper" : "picture") : ""
                                        px: root.px(8)
                                        color: MaterialTheme.surfaceVariantInk
                                    }
                                }
                            }
                        }

                        HoverHandler { cursorShape: Qt.PointingHandCursor }
                        TapHandler {
                            onTapped: {
                                if (slot.hero) root.applySelected();
                                else root.go(slot.idx);
                            }
                        }
                    }
                }
            }

            // footer
            Rectangle {
                width: parent.width
                height: root.px(46)
                radius: Tokens.radius12
                color: MaterialTheme.surfaceContainer

                Row {
                    anchors.fill: parent
                    anchors.margins: root.px(8)
                    spacing: root.px(10)

                    Lb {
                        anchors.verticalCenter: parent.verticalCenter
                        leftPadding: root.px(6)
                        text: "← → select · enter apply · esc close"
                        px: root.px(9)
                        color: MaterialTheme.surfaceVariantInk
                    }

                    Item { width: Math.max(0, parent.width - root.px(330)); height: 1 }

                    RectChip {
                        label: "random"
                        glyph: "shuffle"
                        accent: true
                        onClicked: { Wallpapers.random(); ShellState.setWallpaperOpen(false); }
                    }
                }
            }
        }
    }

    component RectChip: Rectangle {
        id: chip
        property string label: ""
        property string glyph: ""
        property bool accent: false
        signal clicked()
        width: chipRow.implicitWidth + root.px(20)
        height: root.px(32)
        radius: height / 2
        color: chip.accent ? MaterialTheme.primaryContainer
            : chipHover.hovered ? MaterialTheme.surfaceContainerHighest : MaterialTheme.surfaceContainer
        border.width: 1
        border.color: chip.accent ? MaterialTheme.primary : MaterialTheme.outlineVariant
        Row {
            id: chipRow
            anchors.centerIn: parent
            spacing: root.px(5)
            Symbol { anchors.verticalCenter: parent.verticalCenter; text: chip.glyph; px: root.px(14); color: chip.accent ? MaterialTheme.primaryContainerInk : MaterialTheme.surfaceVariantInk }
            Lb { anchors.verticalCenter: parent.verticalCenter; text: chip.label; px: root.px(8); color: chip.accent ? MaterialTheme.primaryContainerInk : MaterialTheme.surfaceVariantInk }
        }
        HoverHandler { id: chipHover; cursorShape: Qt.PointingHandCursor }
        TapHandler { onTapped: chip.clicked() }
    }
}
