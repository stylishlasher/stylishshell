pragma Singleton

import QtQuick
import Quickshell
import "."

// Единый фасад композитора. UI общается только с ним и не знает, Hyprland это,
// MangoWC или Niri. Возможности, которых нет у бэкенда, помечены в capabilities.
Item {
    id: root

    // Порядок важен: вложенный Mango внутри Hyprland наследует HYPRLAND_*,
    // поэтому MANGO_INSTANCE_SIGNATURE должен иметь приоритет над Hyprland.
    readonly property bool isNiri: !!Quickshell.env("NIRI_SOCKET")
    readonly property bool isMango: !root.isNiri && !!Quickshell.env("MANGO_INSTANCE_SIGNATURE")
    readonly property bool isHyprland: !root.isNiri && !root.isMango && !!Quickshell.env("HYPRLAND_INSTANCE_SIGNATURE")

    readonly property var backend: root.isNiri ? niri : (root.isMango ? mango : (root.isHyprland ? hyprland : null))
    readonly property string backendName: root.isNiri ? "niri" : (root.isMango ? "mango" : (root.isHyprland ? "hyprland" : "none"))
    readonly property bool available: root.backend ? root.backend.available : false

    readonly property var capabilities: root.backend ? root.backend.capabilities : ({
        monitors: false, workspaces: false, windows: false, activeWindow: false,
        layout: false, floating: false, fullscreen: false, close: false, focus: false
    })

    readonly property var monitors: root.backend ? root.backend.monitors : []
    readonly property var workspaces: root.backend ? root.backend.workspaces : []
    readonly property var windows: root.backend ? root.backend.windows : []
    readonly property var activeMonitor: root.backend ? root.backend.activeMonitor : null
    readonly property var activeWorkspace: root.backend ? root.backend.activeWorkspace : null
    readonly property var activeWindow: root.backend ? root.backend.activeWindow : null
    readonly property string layout: root.backend ? root.backend.layout : ""
    readonly property bool hasFullscreen: root.backend ? root.backend.hasFullscreen : false
    readonly property bool usingLua: root.backend ? root.backend.usingLua : false

    function monitorFor(screen) { return root.backend ? root.backend.monitorFor(screen) : null; }
    function workspaceForToplevel(toplevel) { return root.backend ? root.backend.workspaceForToplevel(toplevel) : null; }
    function toplevelFor(address) { return root.backend ? root.backend.toplevelFor(address) : null; }
    function focusWorkspace(id) { if (root.backend) root.backend.focusWorkspace(id); }
    function focusRelative(delta) { if (root.backend) root.backend.focusRelative(delta); }
    // Скролл по рабочим столам 1..9 с заворотом; без пауз на стороне шелла.
    function focusWorkspaceStep(delta) {
        const current = root.activeWorkspace;
        const raw = current ? Number(current.id) : 1;
        const id = (raw >= 1 && raw <= 9) ? raw : 1;
        const next = ((id - 1 + delta) % 9 + 9) % 9 + 1;
        root.focusWorkspace(next);
    }
    function focusWindow(address) { if (root.backend) root.backend.focusWindow(address); }
    function closeWindow(address) { if (root.backend) root.backend.closeWindow(address); }
    function toggleFullscreen(address) { if (root.backend) root.backend.toggleFullscreen(address); }
    function toggleFloating(address) { if (root.backend) root.backend.toggleFloating(address); }
    function moveToWorkspace(address, workspace) { if (root.backend) root.backend.moveToWorkspace(address, workspace); }
    function cycleWindow() { if (root.backend) root.backend.cycleWindow(); }
    function refresh() { if (root.backend) root.backend.refresh(); }

    NiriBackend {
        id: niri
        active: root.isNiri
    }

    MangoBackend {
        id: mango
        active: root.isMango
    }

    HyprlandBackend {
        id: hyprland
        active: root.isHyprland
    }
}
