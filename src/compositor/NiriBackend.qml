import QtQuick
import Quickshell
import Quickshell.Io

// Niri backend: niri msg -j outputs/workspaces/windows.
// Воркспейсы мапятся на idx (1..9) для бара; для действий — на реальные id.
Item {
    id: root

    property bool active: false
    property bool available: false

    readonly property var capabilities: ({
        monitors: true,
        workspaces: true,
        windows: true,
        activeWindow: true,
        layout: true,
        floating: true,
        fullscreen: true,
        close: true,
        focus: true
    })

    property var outputsData: ({})
    property var workspacesData: []
    property var windowsData: []
    property string focusedOutputName: ""
    property int revision: 0

    readonly property var monitors: {
        root.revision;
        return Object.keys(root.outputsData).map(name => {
            const o = root.outputsData[name] || {};
            const logical = o.logical || {};
            return {
                id: name,
                name: name,
                description: (o.make || "") + " " + (o.model || ""),
                x: logical.x || 0,
                y: logical.y || 0,
                width: logical.width || 0,
                height: logical.height || 0,
                scale: logical.scale || 1,
                focused: name === root.focusedOutputName,
                activeWorkspace: null,
                reserved: [0, 0, 0, 0]
            };
        });
    }

    readonly property var workspaces: {
        root.revision;
        return root.workspacesData.map(ws => ({
            id: ws.idx !== undefined ? ws.idx : ws.id,
            realId: ws.id,
            name: ws.name || ("workspace " + (ws.idx !== undefined ? ws.idx : ws.id)),
            focused: ws.is_focused === true || ws.is_active === true,
            windows: root.windowsData.filter(w => w.workspace_id === ws.id),
            monitor: ws.output || "",
            layout: ""
        }));
    }

    readonly property var activeWorkspace: root.workspaces.find(w => w.focused) || null

    readonly property var windows: {
        root.revision;
        return root.windowsData.map(w => {
            const ws = root.workspacesData.find(x => x.id === w.workspace_id);
            return {
                address: String(w.id),
                title: w.title || "",
                class: w.app_id || "",
                appId: w.app_id || "",
                workspace: ws ? (ws.idx !== undefined ? ws.idx : ws.id) : -1,
                workspaceName: ws ? (ws.name || "") : "",
                monitor: ws ? (ws.output || "") : "",
                focused: w.is_focused === true,
                fullscreen: w.is_fullscreen === true,
                floating: w.is_floating === true,
                x: w.layout && w.layout.tile_pos_in_workspace_view ? Math.round(w.layout.tile_pos_in_workspace_view[0]) : 0,
                y: w.layout && w.layout.tile_pos_in_workspace_view ? Math.round(w.layout.tile_pos_in_workspace_view[1]) : 0,
                width: w.layout && w.layout.tile_size ? Math.round(w.layout.tile_size[0]) : 0,
                height: w.layout && w.layout.tile_size ? Math.round(w.layout.tile_size[1]) : 0
            };
        });
    }

    readonly property var activeWindow: root.windows.find(w => w.focused) || null
    readonly property var activeMonitor: root.monitors.find(m => m.focused) || root.monitors[0] || null
    readonly property string layout: ""
    readonly property bool hasFullscreen: root.windowsData.some(w => w.is_fullscreen === true)
    readonly property bool usingLua: false

    function monitorFor(screen) {
        if (!screen) return null;
        return root.monitors.find(m => m.name === screen.name) || root.monitors[0] || null;
    }
    function workspaceForToplevel(toplevel) { return null; }
    function toplevelFor(address) { return null; }

    function refresh() {
        if (!root.active || query.running) return;
        query.running = true;
    }

    function _parse(text) {
        const parts = text.split("<<OUT>>").join("").split("<<WS>>");
        const outText = parts[0] || "";
        const rest = parts[1] || "";
        const winSplit = rest.split("<<WIN>>");
        const wsText = winSplit[0] || "";
        const focusSplit = (winSplit[1] || "").split("<<FOCUS>>");
        const winText = focusSplit[0] || "";
        const focusText = focusSplit[1] || "";
        try { const o = JSON.parse(outText); if (o && typeof o === "object") root.outputsData = o; } catch (e) {}
        try { const w = JSON.parse(wsText); if (Array.isArray(w)) root.workspacesData = w; } catch (e) {}
        try { const w = JSON.parse(winText); if (Array.isArray(w)) root.windowsData = w; } catch (e) {}
        try {
            const f = JSON.parse(focusText);
            if (f && f.name) root.focusedOutputName = f.name;
        } catch (e) {}
        root.available = root.monitors.length > 0;
        root.revision += 1;
    }

    function _dispatch(args) {
        if (!root.active) return;
        dispatchProc.command = ["niri", "msg", "action"].concat(args);
        dispatchProc.running = true;
        refreshTimer.restart();
    }

    function focusWorkspace(id) { root._dispatch(["focus-workspace", String(id)]); }
    function focusRelative(delta) {
        const cur = root.activeWorkspace ? root.activeWorkspace.id : 1;
        let next = cur + (delta >= 0 ? 1 : -1);
        if (next > 9) next = 1;
        if (next < 1) next = 9;
        root.focusWorkspace(next);
    }
    function focusWindow(address) { root._dispatch(["focus-window", "--id", String(address)]); }
    function closeWindow(address) { root._dispatch(["close-window", "--id", String(address)]); }
    function toggleFullscreen(address) { root._dispatch(["fullscreen-window", "--id", String(address)]); }
    function toggleFloating(address) { root._dispatch(["toggle-window-floating", "--id", String(address)]); }
    function moveToWorkspace(address, workspace) { root._dispatch(["move-window-to-workspace", "--window-id", String(address), String(workspace)]); }
    function cycleWindow() { root._dispatch(["focus-column-right"]); }

    onActiveChanged: if (active) refresh()

    Timer {
        interval: 1000
        repeat: true
        running: root.active
        triggeredOnStart: true
        onTriggered: root.refresh()
    }

    Timer {
        id: refreshTimer
        interval: 250
        onTriggered: root.refresh()
    }

    Process {
        id: query
        command: ["bash", "-c",
            "echo '<<OUT>>'; niri msg -j outputs; echo '<<WS>>'; niri msg -j workspaces; echo '<<WIN>>'; niri msg -j windows; echo '<<FOCUS>>'; niri msg -j focused-output"]
        stdout: StdioCollector { onStreamFinished: root._parse(this.text) }
    }

    Process {
        id: dispatchProc
        command: ["niri", "msg", "action", "noop"]
        onExited: (code, status) => root.refresh()
    }
}
