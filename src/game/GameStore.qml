pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Состояние игрового overlay: open/pinned widgets, позиции и настройки прицела.
Item {
    id: root

    readonly property string stateDir: (Quickshell.env("XDG_STATE_HOME") || (Quickshell.env("HOME") + "/.local/state")) + "/stylishshell"
    readonly property string filePath: root.stateDir + "/game-overlay.json"

    readonly property var available: [
        { id: "crosshair", name: "Crosshair", glyph: "point_scan" },
        { id: "crosshairSettings", name: "Crosshair settings", glyph: "settings" },
        { id: "resources", name: "Resources", glyph: "browse_activity" },
        { id: "volumeMixer", name: "App mixer", glyph: "volume_up" },
        { id: "recorder", name: "Recorder", glyph: "screen_record" },
        { id: "notes", name: "Notes", glyph: "note_stack" },
        { id: "floatingImage", name: "Image", glyph: "imagesmode" },
        { id: "fpsLimiter", name: "FPS limiter", glyph: "speed" }
    ]

    property var open: ["crosshair", "resources", "volumeMixer", "recorder"]
    property var pinned: []
    property var clickthrough: []

    readonly property var sizes: ({
        resources:        { w: 340, h: 250 },
        crosshairSettings:{ w: 340, h: 400 },
        volumeMixer:      { w: 340, h: 420 },
        recorder:         { w: 320, h: 210 },
        notes:            { w: 360, h: 300 },
        floatingImage:    { w: 400, h: 300 },
        fpsLimiter:       { w: 320, h: 170 }
    })

    readonly property var minSizes: ({
        resources:        { w: 300, h: 200 },
        crosshairSettings:{ w: 300, h: 320 },
        volumeMixer:      { w: 300, h: 320 },
        recorder:         { w: 280, h: 180 },
        notes:            { w: 300, h: 220 },
        floatingImage:    { w: 280, h: 200 },
        fpsLimiter:       { w: 280, h: 150 }
    })

    property var layouts: ({
        resources:        { x: 24, y: 96, w: 340, h: 250 },
        crosshairSettings:{ x: 380, y: 96, w: 340, h: 400 },
        volumeMixer:      { x: 1540, y: 96, w: 340, h: 420 },
        recorder:         { x: 24, y: 358, w: 320, h: 210 },
        notes:            { x: 24, y: 580, w: 360, h: 300 },
        floatingImage:    { x: 400, y: 120, w: 400, h: 300 },
        fpsLimiter:       { x: 400, y: 440, w: 320, h: 170 }
    })

    property string crosshairStyle: "cross"
    property string crosshairColor: "#8ccff0"
    property int crosshairSize: 34
    property int crosshairThickness: 2
    property int crosshairGap: 6
    property bool crosshairDot: true
    property real crosshairOffsetX: 0
    property real crosshairOffsetY: 0
    property string crosshairCode: "c;0;u;8CCFF0;h;1;o;0.5;t;1;d;1;a;1;z;2;0a;0.8;0l;6;0v;6;0g;0;0t;2;0o;3;1b;1;1a;0.35;1l;2;1v;2;1g;0;1t;2;1o;10"

    property bool loaded: false
    property string lastWritten: ""

    function isOpen(id) { return root.open.includes(id); }
    function isPinned(id) { return root.pinned.includes(id); }
    function isClickthrough(id) { return root.clickthrough.includes(id); }

    function toggle(id) {
        if (root.open.includes(id)) {
            root.open = root.open.filter(x => x !== id);
            root.pinned = root.pinned.filter(x => x !== id);
        } else {
            root.open = root.open.concat([id]);
        }
        root.scheduleSave();
    }

    function close(id) {
        root.open = root.open.filter(x => x !== id);
        root.pinned = root.pinned.filter(x => x !== id);
        root.scheduleSave();
    }

    function pin(id, value) {
        if (value && !root.pinned.includes(id)) root.pinned = root.pinned.concat([id]);
        else if (!value) root.pinned = root.pinned.filter(x => x !== id);
        root.scheduleSave();
    }

    function togglePin(id) { root.pin(id, !root.isPinned(id)); }

    function toggleClickthrough(id) {
        if (root.clickthrough.includes(id)) root.clickthrough = root.clickthrough.filter(x => x !== id);
        else root.clickthrough = root.clickthrough.concat([id]);
        root.scheduleSave();
    }

    function center(id, screenW, screenH, scale) {
        const l = root.layoutFor(id);
        const m = root.minSizes[id] || { w: 200, h: 100 };
        const w = Math.max(m.w, l.w);
        const h = Math.max(m.h, l.h);
        const s = scale > 0 ? scale : 1;
        root.setLayout(id, (screenW / s - w) / 2, (screenH / s - h) / 2, w, h);
    }

    function layoutFor(id) {
        const l = root.layouts[id] || { x: 40, y: 120 };
        const s = root.sizes[id] || { w: 320, h: 220 };
        return { x: l.x, y: l.y, w: l.w || s.w, h: l.h || s.h };
    }

    function setLayout(id, x, y, w, h) {
        const next = Object.assign({}, root.layouts);
        const m = root.minSizes[id] || { w: 200, h: 100 };
        next[id] = {
            x: Math.round(x),
            y: Math.round(y),
            w: Math.max(m.w, Math.round(w)),
            h: Math.max(m.h, Math.round(h))
        };
        root.layouts = next;
        root.scheduleSave();
    }

    function setCrosshair(props) {
        if (props.style !== undefined) root.crosshairStyle = props.style;
        if (props.color !== undefined) root.crosshairColor = props.color;
        if (props.size !== undefined) root.crosshairSize = props.size;
        if (props.thickness !== undefined) root.crosshairThickness = props.thickness;
        if (props.gap !== undefined) root.crosshairGap = props.gap;
        if (props.dot !== undefined) root.crosshairDot = props.dot;
        if (props.offsetX !== undefined) root.crosshairOffsetX = props.offsetX;
        if (props.offsetY !== undefined) root.crosshairOffsetY = props.offsetY;
        if (props.code !== undefined) root.crosshairCode = props.code;
        root.scheduleSave();
    }

    function scheduleSave() {
        if (!root.loaded) return;
        saveTimer.restart();
    }

    function _load() {
        let text = "";
        try { text = file.text(); } catch (e) {}
        if (text && text.length > 1) {
            try {
                const d = JSON.parse(text);
                if (Array.isArray(d.open)) root.open = d.open;
                if (Array.isArray(d.pinned)) root.pinned = d.pinned;
                if (Array.isArray(d.clickthrough)) root.clickthrough = d.clickthrough;
                if (d.layouts) {
                    const merged = Object.assign({}, d.layouts);
                    Object.keys(root.minSizes).forEach(id => {
                        if (!merged[id]) return;
                        merged[id].w = Math.max(root.minSizes[id].w, merged[id].w || root.sizes[id].w);
                        merged[id].h = Math.max(root.minSizes[id].h, merged[id].h || root.sizes[id].h);
                    });
                    root.layouts = merged;
                }
                if (d.crosshair) {
                    root.crosshairStyle = d.crosshair.style || root.crosshairStyle;
                    root.crosshairColor = d.crosshair.color || root.crosshairColor;
                    root.crosshairSize = d.crosshair.size || root.crosshairSize;
                    root.crosshairThickness = d.crosshair.thickness || root.crosshairThickness;
                    root.crosshairGap = d.crosshair.gap !== undefined ? d.crosshair.gap : root.crosshairGap;
                    root.crosshairDot = d.crosshair.dot !== undefined ? d.crosshair.dot : root.crosshairDot;
                    root.crosshairOffsetX = d.crosshair.offsetX || 0;
                    root.crosshairOffsetY = d.crosshair.offsetY || 0;
                    root.crosshairCode = d.crosshair.code || root.crosshairCode;
                }
            } catch (e) {}
        }
        root.loaded = true;
        root.lastWritten = text;
    }

    function _save() {
        if (!root.loaded) return;
        const payload = JSON.stringify({
            open: root.open,
            pinned: root.pinned,
            clickthrough: root.clickthrough,
            layouts: root.layouts,
            crosshair: {
                style: root.crosshairStyle,
                color: root.crosshairColor,
                size: root.crosshairSize,
                thickness: root.crosshairThickness,
                gap: root.crosshairGap,
                dot: root.crosshairDot,
                offsetX: root.crosshairOffsetX,
                offsetY: root.crosshairOffsetY,
                code: root.crosshairCode
            }
        }, null, 2);
        if (payload === root.lastWritten) return;
        root.lastWritten = payload;
        file.setText(payload);
    }

    Component.onCompleted: mkdir.running = true

    Process {
        id: mkdir
        command: ["mkdir", "-p", root.stateDir]
        onExited: (code, status) => {
            if (!root.loaded) root._load();
            root.scheduleSave();
        }
    }

    FileView {
        id: file
        path: root.filePath
        blockLoading: true
        printErrors: false
        onLoaded: root._load()
    }

    Timer { id: saveTimer; interval: 300; onTriggered: root._save() }
}
