import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import "../theme"
import "../components"
import "../services"
import "../compositor"
import "."

// Рабочий стол с виджетами. Обычно Bottom (под окнами), в edit mode — Overlay.
PanelWindow {
    id: root

    required property var screenData
    property var layout: null

    readonly property real s: root.layout ? root.layout.scale : 1
    readonly property bool desktopVisible: {
        const ws = Compositor.activeWorkspace;
        return ws ? ws.windows.length === 0 : true;
    }
    readonly property bool editing: ShellState.widgetsEditing
    readonly property var sources: ({
        clock: clockComponent,
        weather: weatherComponent,
        player: playerComponent,
        system: systemComponent,
        calendar: calendarComponent,
        notes: notesComponent,
        todo: todoComponent,
        pomodoro: pomodoroComponent,
        battery: batteryComponent,
        visualizer: visualizerComponent,
        lyrics: lyricsComponent,
        equalizer: equalizerComponent
    })

    screen: root.screenData
    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }
    color: "transparent"
    visible: !ShellState.widgetPickerOpen && (root.editing || (root.desktopVisible && !Compositor.hasFullscreen))
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: root.editing ? WlrLayer.Overlay : WlrLayer.Bottom
    WlrLayershell.namespace: "stylishshell-widgets"
    focusable: true
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand

    IpcHandler {
        target: "widgets"
        function toggleEdit(): void { ShellState.widgetsEditing = !ShellState.widgetsEditing; }
        function close(): void { ShellState.widgetsEditing = false; }
        function add(type: string): void { WidgetStore.add(type); }
    }

    Binding {
        target: Weather
        property: "active"
        value: root.visible && WidgetStore.has("weather")
    }
    Binding {
        target: SysStats
        property: "active"
        value: root.visible && WidgetStore.has("system")
    }
    Binding {
        target: Lyrics
        property: "active"
        value: root.visible && WidgetStore.has("lyrics")
    }
    Binding {
        target: Equalizer
        property: "active"
        value: root.visible && WidgetStore.has("equalizer")
    }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.RightButton
        onClicked: (mouse) => ShellState.openDesktopMenu(mouse.x, mouse.y)
    }

    Canvas {
        id: dotsCanvas
        anchors.fill: parent
        visible: root.editing
        opacity: 0.45
        onPaint: {
            const ctx = getContext("2d");
            ctx.reset();
            const step = WidgetStore.grid * root.s;
            ctx.fillStyle = MaterialTheme.surfaceVariantInk;
            for (let x = step; x < width; x += step)
                for (let y = step * 2; y < height; y += step)
                    ctx.fillRect(x, y, 1.5, 1.5);
        }
        Connections {
            target: WidgetStore
            function onWidgetsChanged() { if (dotsCanvas) dotsCanvas.requestPaint(); }
        }
        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()
    }

    Repeater {
        model: WidgetStore.widgets
        WidgetFrame {
            required property var modelData
            widgetData: modelData
            editMode: root.editing
            scale: root.s
            sources: root.sources
        }
    }

    // edit toolbar
    Rectangle {
        visible: root.editing
        anchors.bottom: parent.bottom
        anchors.bottomMargin: root.s * 18
        anchors.horizontalCenter: parent.horizontalCenter
        width: toolbar.width + root.s * 24
        height: toolbar.height + root.s * 16
        radius: Tokens.radius12
        color: MaterialTheme.surfaceContainerHigh
        border.width: 1
        border.color: MaterialTheme.outlineVariant

        RowLayout {
            id: toolbar
            anchors.centerIn: parent
            spacing: root.s * 6

            Lb { text: "widgets"; color: MaterialTheme.primary; px: root.s * 9 }

            Repeater {
                model: WidgetStore.types
                SignalButton {
                    required property string modelData
                    label: WidgetStore.meta[modelData].name
                    onClicked: WidgetStore.add(modelData)
                }
            }

            SignalButton {
                label: "done"
                accent: true
                selected: true
                onClicked: ShellState.widgetsEditing = false
            }
        }
    }

    Component { id: clockComponent; ClockWidget {} }
    Component { id: weatherComponent; WeatherWidget {} }
    Component { id: playerComponent; PlayerWidget {} }
    Component { id: systemComponent; SystemWidget {} }
    Component { id: calendarComponent; CalendarWidget {} }
    Component { id: notesComponent; NotesWidget {} }
    Component { id: todoComponent; TodoWidget {} }
    Component { id: pomodoroComponent; PomodoroWidget {} }
    Component { id: batteryComponent; BatteryWidget {} }
    Component { id: visualizerComponent; VisualizerWidget {} }
    Component { id: lyricsComponent; LyricsWidget {} }
    Component { id: equalizerComponent; EqualizerWidget {} }
}
