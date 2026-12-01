import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland

// Hyprland-бэкенд: нормализует объекты Quickshell в простые JS-объекты.
// Никакого hyprctl-поллинга: состояние приходит из Hyprland-модуля Quickshell,
// а rawEvent только пересобирает снимок (с коалесингом 50 мс).
Item {
    id: root

    property bool active: true
    property int revision: 0

    readonly property bool available: !!Quickshell.env("HYPRLAND_INSTANCE_SIGNATURE")
    readonly property bool usingLua: Hyprland.usingLua

    readonly property var capabilities: ({
        monitors: true,
        workspaces: true,
        windows: true,
        activeWindow: true,
        layout: true,
        floating: true,
        fullscreen: true,
        close: true,
        focus: true,
        lua: root.usingLua
    })

    function monitorInfo(m) {
        if (!m) return null;
        return {
            id: m.id,
            name: m.name,
            description: m.description,
            width: m.width,
            height: m.height,
            scale: m.scale,
            x: m.x,
            y: m.y,
            focused: m.focused === true,
            activeWorkspace: root.workspaceInfo(m.activeWorkspace)
        };
    }

    function workspaceInfo(w) {
        if (!w) return null;
        return {
            id: w.id,
            name: w.name,
            active: w.active === true,
            focused: w.focused === true,
            urgent: w.urgent === true,
            hasFullscreen: w.hasFullscreen === true,
            monitor: w.monitor ? w.monitor.name : "",
            monitorId: w.monitor ? w.monitor.id : -1,
            layout: w.lastIpcObject && w.lastIpcObject.tiledLayout ? w.lastIpcObject.tiledLayout : "",
            windows: w.toplevels ? w.toplevels.values.map(t => root.windowInfo(t, w)) : []
        };
    }

    function activeWindowAddress() {
        const w = Hyprland.focusedWorkspace;
        if (w && w.lastIpcObject && w.lastIpcObject.lastwindow) return w.lastIpcObject.lastwindow;
        const top = ToplevelManager.activeToplevel;
        return top && top.lastIpcObject && top.lastIpcObject.address ? top.lastIpcObject.address : "";
    }

    function windowInfo(t, w) {
        if (!t) return null;
        const ipc = t.lastIpcObject || {};
        const at = ipc.at || [0, 0];
        const size = ipc.size || [0, 0];
        const activeAddr = root.activeWindowAddress();
        return {
            id: ipc.address || (t.appId + ":" + t.title),
            address: ipc.address || "",
            title: t.title || "",
            appId: t.appId || "",
            class: ipc.class || t.appId || "",
            workspace: w ? w.id : (ipc.workspace ? ipc.workspace.id : -1),
            workspaceName: w ? w.name : (ipc.workspace ? ipc.workspace.name : ""),
            monitor: w && w.monitor ? w.monitor.name : "",
            focused: t.activated === true || (!!activeAddr && ipc.address === activeAddr),
            fullscreen: t.fullscreen === true,
            minimized: t.minimized === true,
            floating: ipc.floating === true,
            x: at[0] || 0,
            y: at[1] || 0,
            width: size[0] || 0,
            height: size[1] || 0
        };
    }

    function workspaceForToplevel(t) {
        if (!t || !Hyprland.workspaces) return null;
        const ipc = t.lastIpcObject;
        if (ipc && ipc.workspace && ipc.workspace.id !== undefined) {
            const byId = Hyprland.workspaces.values.find(w => w.id === ipc.workspace.id);
            if (byId) return byId;
        }
        return Hyprland.workspaces.values.find(w => w.toplevels && w.toplevels.values.indexOf(t) !== -1) || null;
    }

    readonly property var monitors: {
        root.revision;
        return Hyprland.monitors.values.map(m => root.monitorInfo(m));
    }

    readonly property var workspaces: {
        root.revision;
        return Hyprland.workspaces.values.map(w => root.workspaceInfo(w));
    }

    readonly property var windows: {
        root.revision;
        return Hyprland.toplevels.values.map(t => root.windowInfo(t, root.workspaceForToplevel(t)));
    }

    readonly property var activeMonitor: {
        root.revision;
        return root.monitorInfo(Hyprland.focusedMonitor);
    }

    readonly property var activeWorkspace: {
        root.revision;
        return root.workspaceInfo(Hyprland.focusedWorkspace);
    }

    readonly property var activeWindow: {
        root.revision;
        const addr = root.activeWindowAddress();
        if (addr) {
            const match = root.windows.find(w => w.address === addr);
            if (match) return match;
        }
        const top = ToplevelManager.activeToplevel;
        return root.windowInfo(top, root.workspaceForToplevel(top));
    }

    readonly property string layout: {
        root.revision;
        const w = Hyprland.focusedWorkspace;
        return w && w.lastIpcObject && w.lastIpcObject.tiledLayout ? w.lastIpcObject.tiledLayout : "";
    }

    readonly property bool hasFullscreen: {
        root.revision;
        const w = Hyprland.focusedWorkspace;
        return w ? w.hasFullscreen === true : false;
    }

    function monitorFor(screen) {
        return Hyprland.monitorFor(screen);
    }

    function toplevelFor(address) {
        const normalized = String(address || "").toLowerCase();
        if (!normalized) return null;
        const list = ToplevelManager.toplevels.values;
        for (let i = 0; i < list.length; i++) {
            const toplevel = list[i];
            const raw = toplevel.HyprlandToplevel ? toplevel.HyprlandToplevel.address : "";
            if (!raw) continue;
            const value = ("0x" + String(raw).replace(/^0x/, "")).toLowerCase();
            if (value === normalized) return toplevel;
        }
        return null;
    }

    // ---- actions ----
    function _quote(v) {
        return String(v).split("\\").join("\\\\").split('"').join('\\"');
    }

    function focusWorkspace(id) {
        if (root.usingLua) Hyprland.dispatch('hl.dsp.focus({ workspace = "' + root._quote(id) + '" })');
        else Hyprland.dispatch("workspace " + id);
    }

    function focusRelative(delta) {
        const step = delta >= 0 ? "+1" : "-1";
        if (root.usingLua) Hyprland.dispatch('hl.dsp.focus({ workspace = "' + step + '" })');
        else Hyprland.dispatch("workspace " + step);
    }

    function _toplevel(address) {
        if (!address) return null;
        return Hyprland.toplevels.values.find(t => {
            const ipc = t.lastIpcObject;
            return ipc && ipc.address === address;
        }) || null;
    }

    function focusWindow(address) {
        if (!address) return;
        if (root.usingLua) Hyprland.dispatch('hl.dsp.window.focus({ window = "address:' + root._quote(address) + '" })');
        else Hyprland.dispatch("focuswindow address:" + address);
    }

    function closeWindow(address) {
        if (!address) return;
        if (root.usingLua) Hyprland.dispatch('hl.dsp.window.close({ window = "address:' + root._quote(address) + '" })');
        else Hyprland.dispatch("killwindow address:" + address);
    }

    function toggleFullscreen(address) {
        const t = root._toplevel(address);
        if (t) t.fullscreen = !t.fullscreen;
    }

    function toggleFloating(address) {
        if (root.usingLua) {
            const win = address ? 'window = "address:' + root._quote(address) + '"' : "";
            Hyprland.dispatch("hl.dsp.window.float({" + win + "})");
        } else {
            Hyprland.dispatch("togglefloating" + (address ? " address:" + address : ""));
        }
    }

    function moveToWorkspace(address, workspace) {
        if (!address) return;
        if (root.usingLua) {
            Hyprland.dispatch('hl.dsp.window.move({ workspace = "' + root._quote(workspace) + '", window = "address:' + root._quote(address) + '" })');
        } else {
            Hyprland.dispatch("movetoworkspace " + workspace + ",address:" + address);
        }
    }

    function cycleWindow() {
        if (root.usingLua) Hyprland.dispatch("hl.dsp.window.cycle_next()");
        else Hyprland.dispatch("cyclenext");
    }

    function refresh() {
        Hyprland.refreshMonitors();
        Hyprland.refreshWorkspaces();
        Hyprland.refreshToplevels();
        root.revision++;
    }

    Connections {
        target: Hyprland
        function onRawEvent(event) { bump.restart(); }
    }

    Timer {
        id: bump
        interval: 50
        onTriggered: root.revision++
    }
}
