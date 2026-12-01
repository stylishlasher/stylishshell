pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Реестр и раскладка виджетов. Хранит layout, notes и todo в state-dir.
// В фазе 8 переедет в общий config.json, но API останется тем же.
Item {
    id: root

    readonly property string stateDir: (Quickshell.env("XDG_STATE_HOME") || (Quickshell.env("HOME") + "/.local/state")) + "/stylishshell"
    readonly property string filePath: root.stateDir + "/widgets.json"
    readonly property int grid: 24

    readonly property var meta: ({
        clock:     { name: "Clock",        w: 360, h: 200, minW: 220, minH: 120 },
        weather:   { name: "Weather",      w: 280, h: 220, minW: 220, minH: 180 },
        player:    { name: "Player",       w: 420, h: 260, minW: 300, minH: 200 },
        system:    { name: "System",       w: 320, h: 220, minW: 260, minH: 180 },
        calendar:  { name: "Calendar",     w: 320, h: 260, minW: 260, minH: 220 },
        notes:     { name: "Notes",        w: 320, h: 260, minW: 240, minH: 160 },
        todo:      { name: "To Do",        w: 320, h: 300, minW: 260, minH: 200 },
        pomodoro:  { name: "Pomodoro",     w: 280, h: 220, minW: 220, minH: 180 },
        battery:   { name: "Battery",      w: 280, h: 120, minW: 220, minH: 100 },
        visualizer:{ name: "Visualizer",   w: 360, h: 220, minW: 240, minH: 140 },
        lyrics:    { name: "Lyrics",       w: 360, h: 220, minW: 260, minH: 160 },
        equalizer: { name: "Equalizer",    w: 300, h: 220, minW: 260, minH: 180 }
    })

    readonly property var defaultLayout: [
        { id: "clock",      type: "clock",      x: 80,   y: 80,  w: 360, h: 200 },
        { id: "weather",    type: "weather",    x: 80,   y: 300, w: 280, h: 220 },
        { id: "player",     type: "player",     x: 380,  y: 80,  w: 420, h: 260 },
        { id: "system",     type: "system",     x: 820,  y: 80,  w: 320, h: 220 },
        { id: "calendar",   type: "calendar",   x: 820,  y: 320, w: 320, h: 240 },
        { id: "notes",      type: "notes",      x: 80,   y: 540, w: 320, h: 260 },
        { id: "todo",       type: "todo",       x: 420,  y: 540, w: 320, h: 300 },
        { id: "pomodoro",   type: "pomodoro",   x: 1160, y: 80,  w: 280, h: 220 },
        { id: "battery",    type: "battery",    x: 1160, y: 320, w: 280, h: 120 },
        { id: "visualizer", type: "visualizer", x: 1480, y: 80,  w: 360, h: 220 },
        { id: "lyrics",     type: "lyrics",     x: 1480, y: 320, w: 360, h: 220 },
        { id: "equalizer",  type: "equalizer",  x: 1160, y: 480, w: 300, h: 220 }
    ]

    property var widgets: root.defaultLayout
    property string notes: ""
    property var todos: []
    property bool loaded: false
    property string lastWritten: ""

    readonly property var types: ["clock", "weather", "player", "system", "calendar", "notes", "todo", "pomodoro", "battery", "visualizer", "lyrics", "equalizer"]

    function has(type) {
        return root.widgets.some(w => w.type === type);
    }

    function snap(v) {
        return Math.round(v / root.grid) * root.grid;
    }

    function add(type) {
        const m = root.meta[type];
        if (!m) return;
        const count = root.widgets.length;
        const id = type + "-" + Date.now();
        root.widgets = root.widgets.concat([{
            id: id,
            type: type,
            x: root.snap(80 + (count % 4) * 40),
            y: root.snap(80 + (count % 5) * 40),
            w: m.w,
            h: m.h
        }]);
        root.scheduleSave();
    }

    function remove(id) {
        root.widgets = root.widgets.filter(w => w.id !== id);
        root.scheduleSave();
    }

    function update(id, props) {
        root.widgets = root.widgets.map(w => w.id === id ? Object.assign({}, w, props) : w);
        root.scheduleSave();
    }

    function move(id, x, y) {
        root.update(id, { x: Math.max(0, root.snap(x)), y: Math.max(0, root.snap(y)) });
    }

    function resize(id, w, h) {
        const item = root.widgets.find(w => w.id === id);
        if (!item) return;
        const m = root.meta[item.type] || { minW: 160, minH: 120 };
        root.update(id, {
            w: Math.max(m.minW, root.snap(w)),
            h: Math.max(m.minH, root.snap(h))
        });
    }

    function setNotes(text) {
        root.notes = text;
        root.scheduleSave();
    }

    function addTodo(text) {
        const t = String(text || "").trim();
        if (!t) return;
        root.todos = root.todos.concat([{ text: t, done: false }]);
        root.scheduleSave();
    }

    function toggleTodo(index) {
        root.todos = root.todos.map((t, i) => i === index ? Object.assign({}, t, { done: !t.done }) : t);
        root.scheduleSave();
    }

    function removeTodo(index) {
        root.todos = root.todos.filter((t, i) => i !== index);
        root.scheduleSave();
    }

    function scheduleSave() {
        if (!root.loaded) return;
        saveTimer.restart();
    }

    function _load() {
        let text = "";
        try { text = file.text(); } catch (e) { text = ""; }
        if (text && text.length > 1) {
            try {
                const d = JSON.parse(text);
                if (d && Array.isArray(d.layout) && d.layout.length) root.widgets = d.layout;
                if (d && typeof d.notes === "string") root.notes = d.notes;
                if (d && Array.isArray(d.todos)) root.todos = d.todos;
            } catch (e) {}
        }
        root.loaded = true;
        root.lastWritten = text;
    }

    function _save() {
        if (!root.loaded) return;
        const payload = JSON.stringify({
            version: 1,
            layout: root.widgets,
            notes: root.notes,
            todos: root.todos
        }, null, 2);
        if (payload === root.lastWritten) return;
        root.lastWritten = payload;
        file.setText(payload);
    }

    Component.onCompleted: {
        mkdir.running = true;
    }

    Process {
        id: mkdir
        command: ["mkdir", "-p", root.stateDir]
        onExited: (code, status) => {
            if (!root.loaded) root._load();
            if (!root.loaded || !file.loaded) saveTimer.restart();
            else if (code === 0) root.scheduleSave();
        }
    }

    FileView {
        id: file
        path: root.filePath
        blockLoading: true
        printErrors: false
        onLoaded: root._load()
    }

    Timer {
        id: saveTimer
        interval: 300
        onTriggered: root._save()
    }
}
