import QtQuick
import Quickshell
import Quickshell.Io

// MangoWC backend: mmsg JSON → те же объекты, что у Hyprland-бэкенда.
// Mango живёт на тегах (1..9 на монитор); UI видит их как воркспейсы.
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

    property var monitorsData: []
    property var clientsData: []
    property int revision: 0

    readonly property var monitors: {
        root.revision;
        return root.monitorsData.map(m => ({
            id: m.name,
            name: m.name,
            x: m.x,
            y: m.y,
            description: m.name,
            width: m.width,
            height: m.height,
            scale: m.scale || 1,
            focused: root.focusedMonitorName === m.name,
            activeWorkspace: null,
            reserved: [0, 0, 0, 0]
        }));
    }

    readonly property string focusedMonitorName: {
        root.revision;
        const focused = root.clientsData.find(c => c.is_focused === true);
        if (focused) return focused.monitor;
        const m = root.monitorsData.find(x => x.active === true);
        return m ? m.name : (root.monitorsData[0] ? root.monitorsData[0].name : "");
    }

    readonly property var activeMonitor: root.monitors.find(m => m.focused) || root.monitors[0] || null

    readonly property var workspaces: {
        root.revision;
        const out = [];
        root.monitorsData.forEach(monitor => {
            (monitor.tags || []).forEach(tag => {
                out.push({
                    id: tag.index,
                    name: "tag " + tag.index,
                    focused: monitor.name === root.focusedMonitorName && tag.is_active === true,
                    windows: root.clientsData.filter(c =>
                        c.monitor === monitor.name &&
                        Array.isArray(c.tags) && c.tags.indexOf(tag.index) !== -1),
                    monitor: monitor.name,
                    layout: tag.layout || ""
                });
            });
        });
        return out;
    }

    readonly property var activeWorkspace: root.workspaces.find(w => w.focused) || null

    readonly property var windows: {
        root.revision;
        return root.clientsData.map(c => ({
            address: String(c.id),
            title: c.title || "",
            class: c.appid || "",
            appId: c.appid || "",
            workspace: Array.isArray(c.tags) && c.tags.length ? c.tags[0] : -1,
            workspaceName: Array.isArray(c.tags) && c.tags.length ? "tag " + c.tags[0] : "",
            monitor: c.monitor || "",
            focused: c.is_focused === true,
            fullscreen: c.is_fullscreen === true,
            floating: c.is_floating === true,
            x: c.x || 0,
            y: c.y || 0,
            width: c.width || 0,
            height: c.height || 0
        }));
    }

    readonly property var activeWindow: root.windows.find(w => w.focused) || null
    readonly property string layout: root.activeWorkspace ? root.activeWorkspace.layout : ""
    readonly property bool hasFullscreen: root.clientsData.some(c => c.is_fullscreen === true && c.is_visible === true)
    readonly property bool usingLua: false

    function monitorFor(screen) {
        if (!screen) return null;
        return root.monitors.find(m => m.name === screen.name) || root.monitors[0] || null;
    }

    function workspaceForToplevel(toplevel) { return null; }
    function toplevelFor(address) { return null; }

    function refresh() {
        if (!root.active) return;
        if (!monitorsProc.running) monitorsProc.running = true;
        if (!clientsProc.running) clientsProc.running = true;
    }

    function _parseMonitors(text) {
        try {
            const data = JSON.parse(text);
            if (data && Array.isArray(data.monitors)) {
                root.monitorsData = data.monitors;
                root.available = data.monitors.length > 0;
                root.revision += 1;
            }
        } catch (e) {}
    }

    function _parseClients(text) {
        try {
            const data = JSON.parse(text);
            if (data && Array.isArray(data.clients)) {
                root.clientsData = data.clients;
                root.revision += 1;
            }
        } catch (e) {}
    }

    function _dispatch(cmd) {
        if (!root.active) return;
        dispatchProc.command = ["mmsg", "dispatch", cmd];
        dispatchProc.running = true;
        refreshTimer.restart();
    }

    function focusWorkspace(id) { root._dispatch("view," + id); }
    function focusRelative(delta) {
        const current = root.activeWorkspace ? root.activeWorkspace.id : 1;
        let next = current + (delta >= 0 ? 1 : -1);
        if (next > 9) next = 1;
        if (next < 1) next = 9;
        root.focusWorkspace(next);
    }
    function focusWindow(address) { root._dispatch("focusid," + address); }
    function closeWindow(address) { root._dispatch("killclient client," + address); }
    function toggleFullscreen(address) { root._dispatch("togglefullscreen client," + address); }
    function toggleFloating(address) { root._dispatch("togglefloating client," + address); }
    function moveToWorkspace(address, workspace) { root._dispatch("tag," + workspace + " client," + address); }
    function cycleWindow() { root._dispatch("focusstack,next"); }

    onActiveChanged: if (active) refresh()

    Timer {
        id: pollTimer
        interval: 1000
        repeat: true
        running: root.active
        triggeredOnStart: true
        onTriggered: root.refresh()
    }

    Timer {
        id: refreshTimer
        interval: 280
        onTriggered: root.refresh()
    }

    Process {
        id: monitorsProc
        command: ["mmsg", "get", "all-monitors"]
        stdout: StdioCollector { onStreamFinished: root._parseMonitors(this.text) }
    }

    Process {
        id: clientsProc
        command: ["mmsg", "get", "all-clients"]
        stdout: StdioCollector { onStreamFinished: root._parseClients(this.text) }
    }

    Process {
        id: dispatchProc
        command: ["mmsg", "dispatch", "noop"]
        onExited: (code, status) => root.refresh()
    }
}
