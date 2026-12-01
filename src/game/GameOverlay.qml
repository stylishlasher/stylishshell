import QtQuick
import Quickshell
import Quickshell.Io
import "../theme"
import "../services"
import "."

// Игровой overlay в духе end-4: taskbar, pinnable widget-окна, отдельный click-through прицел.
Scope {
    id: root
    required property var screenData
    property var layout: null

    GameCrosshair {
        screenData: root.screenData
        layout: root.layout
    }

    GameTaskbar {
        screenData: root.screenData
        layout: root.layout
    }

    GameWidgetWindow { widgetId: "resources"; screenData: root.screenData; layout: root.layout }
    GameWidgetWindow { widgetId: "volumeMixer"; screenData: root.screenData; layout: root.layout }
    GameWidgetWindow { widgetId: "recorder"; screenData: root.screenData; layout: root.layout }
    GameWidgetWindow { widgetId: "notes"; screenData: root.screenData; layout: root.layout }
    GameWidgetWindow { widgetId: "floatingImage"; screenData: root.screenData; layout: root.layout }
    GameWidgetWindow { widgetId: "fpsLimiter"; screenData: root.screenData; layout: root.layout }
    GameWidgetWindow { widgetId: "crosshairSettings"; screenData: root.screenData; layout: root.layout }

    Binding {
        target: SysStats
        property: "gameActive"
        value: ShellState.gameOpen
    }

    IpcHandler {
        target: "game"
        function toggle(): void { ShellState.gameOpen = !ShellState.gameOpen; }
        function open(): void { ShellState.gameOpen = true; }
        function close(): void { ShellState.gameOpen = false; }
        function record(): void { Recorder.toggle(); }
        function gameMode(): void { GameMode.toggle(); }
        function toggleWidget(id: string): void { GameStore.toggle(id); }
        function resize(id: string, w: int, h: int): void { const l = GameStore.layoutFor(id); GameStore.setLayout(id, l.x, l.y, w, h); }
        function move(id: string, x: int, y: int): void { const l = GameStore.layoutFor(id); GameStore.setLayout(id, x, y, l.w, l.h); }
        function center(id: string): void { GameStore.center(id, root.screenData ? root.screenData.width : 1920, root.screenData ? root.screenData.height : 1200, root.layout ? root.layout.scale : 1); }
        function pin(id: string, on: bool): void { GameStore.pin(id, on); }
        function clickthrough(id: string, on: bool): void { if (GameStore.isClickthrough(id) !== on) GameStore.toggleClickthrough(id); }
    }
}
