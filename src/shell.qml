import QtQuick
import Quickshell
import Quickshell.Io
import "gallery"
import "panels"
import "compositor"
import "shell"
import "services"

// StylishShell. По умолчанию — рабочий каркас; Gallery и CompositorProbe
// остаются доступны через STYLISHSHELL_VIEW для проверки.
ShellRoot {
    id: shell

    FontLoader { source: Qt.resolvedUrl("assets/fonts/Doto[ROND,wght].ttf") }
    FontLoader { source: Qt.resolvedUrl("assets/fonts/SpaceGrotesk-Regular.otf") }
    FontLoader { source: Qt.resolvedUrl("assets/fonts/SpaceGrotesk-Medium.otf") }
    FontLoader { source: Qt.resolvedUrl("assets/fonts/SpaceGrotesk-SemiBold.otf") }
    FontLoader { source: Qt.resolvedUrl("assets/fonts/SpaceMono-Regular.ttf") }

    readonly property string view: Quickshell.env("STYLISHSHELL_VIEW") || "shell"

    Variants {
        model: Quickshell.screens

        Loader {
            required property var modelData
            sourceComponent: shell.view === "gallery"
                ? galleryView
                : shell.view === "compositor"
                    ? compositorView
                    : mainView
            onLoaded: if (item) item.screenData = modelData
        }
    }

    Component { id: mainView; MainScreen {} }
    Component { id: galleryView; Gallery {} }
    Component { id: compositorView; CompositorProbe {} }

    // cava живёт только пока играет музыка.
    Binding {
        target: Cava
        property: "active"
        value: Media.playing
    }

    IpcHandler {
        target: "shell"
        function toggleSidebar(): void { ShellState.toggleSidebar(); }
        function openSidebar(): void { ShellState.setSidebar(true); }
        function closeSidebar(): void { ShellState.setSidebar(false); }
        function toggleBarMode(): void { ShellState.toggleBarMode(); }
        function toggleCalendar(): void { ShellState.calendarCollapsed = !ShellState.calendarCollapsed; }
        function setBarMode(mode: string): void { ShellState.barMode = mode; }
        function setFrameThickness(v: int): void { ShellState.frameThickness = v; }
        function setFrameRadius(v: int): void { ShellState.frameRadius = v; }
        function toggleDashboard(): void { ShellState.toggleDashboard(); }
        function toggleWidgetEdit(): void { ShellState.widgetsEditing = !ShellState.widgetsEditing; }
        function addWidget(): void { ShellState.setWidgetPicker(true); }
        function toggleLauncher(): void { ShellState.toggleLauncher(); }
        function toggleSettings(): void { ShellState.toggleSettings(); }
        function openSettings(group: string): void { ShellState.openSettings(group); }
        function toggleNightLight(): void { NightLight.toggle(); }
        function toggleGame(): void { ShellState.gameOpen = !ShellState.gameOpen; }
        function toggleGameMode(): void { GameMode.toggle(); }
        function openDesktopMenu(): void { ShellState.openDesktopMenu(420, 320); }
        function closeDesktopMenu(): void { ShellState.closeDesktopMenu(); }
        function openDashboard(): void { ShellState.setDashboard(true); }
        function closeDashboard(): void { ShellState.setDashboard(false); }
        function quit(): void { Qt.quit(); }
    }

    IpcHandler {
        target: "wallpaper"
        function toggle(): void { ShellState.toggleWallpapers(); }
        function open(): void { ShellState.setWallpaperOpen(true); }
        function close(): void { ShellState.setWallpaperOpen(false); }
        function random(): void { Wallpaper.random(); }
    }

    IpcHandler {
        target: "overview"
        function toggle(): void { ShellState.toggleOverview(); }
        function open(): void { ShellState.setOverview(true); }
        function close(): void { ShellState.setOverview(false); }
    }

    IpcHandler {
        target: "workspaces"
        function next(): void { Compositor.focusWorkspaceStep(1); }
        function prev(): void { Compositor.focusWorkspaceStep(-1); }
        function focus(id: int): void { Compositor.focusWorkspace(id); }
    }

    IpcHandler {
        target: "fkeys"
        function run(n: int): void {
            switch (n) {
            case 1: ShellState.setCheatsheet(!ShellState.cheatsheetOpen); break;
            case 2: ShellState.toggleLauncher(); break;
            case 3: ShellState.toggleSidebar(); break;
            case 4: ShellState.toggleOverview(); break;
            case 5: ShellState.toggleSettings(); break;
            case 6: ShellState.toggleWallpapers(); break;
            case 7: Media.previous(); break;
            case 8: Media.toggle(); break;
            case 9: Media.next(); break;
            case 10: Quickshell.execDetached(["bash", "-c", "mkdir -p \"$HOME/Pictures/Screenshots\"; grim \"$HOME/Pictures/Screenshots/$(date +%Y%m%d_%H%M%S).png\""]); break;
            case 11: if (Compositor.activeWindow) Compositor.toggleFullscreen(Compositor.activeWindow.address); break;
            case 12: Lock.lock(); break;
            }
        }
    }

    IpcHandler {
        target: "launcher"
        function toggle(): void { ShellState.toggleLauncher(); }
        function open(): void { ShellState.setLauncher(true); }
        function close(): void { ShellState.setLauncher(false); }
        function apps(): void { Launcher.setMode("apps"); ShellState.setLauncher(true); }
        function emoji(): void {
            if (ShellState.launcherOpen && Launcher.mode === "emoji") ShellState.setLauncher(false);
            else { Launcher.setMode("emoji"); ShellState.setLauncher(true); }
        }
        function clipboard(): void {
            if (ShellState.launcherOpen && Launcher.mode === "clipboard") ShellState.setLauncher(false);
            else { Launcher.setMode("clipboard"); ShellState.setLauncher(true); }
        }
    }

    BrowserWindow {}

    // Фаза 7.5: сессионная блокировка в духе Caelestia.
    LockScreen {}

    IpcHandler {
        target: "browser"
        function open(url: string): void { ShellState.browserOpen = true; if (url) ShellState.browserPinned = true; }
        function close(): void { ShellState.browserOpen = false; ShellState.browserPinned = false; }
    }

    Component.onCompleted: ThemeGenerator.schedule()
}
