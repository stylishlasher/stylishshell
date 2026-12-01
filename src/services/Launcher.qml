pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Лаунчер: поиск .desktop-приложений, frecency, команды через `>`.
// UI живёт в panels/Launcher.qml; состояние открытия — ShellState.launcherOpen.
Item {
    id: root

    readonly property string stateDir: (Quickshell.env("XDG_STATE_HOME") || (Quickshell.env("HOME") + "/.local/state")) + "/stylishshell"
    readonly property string filePath: root.stateDir + "/launcher.json"

    property string query: ""
    property string mode: "apps" // apps | emoji | clipboard
    property int selected: 0
    property var usage: ({})
    property bool loaded: false
    property string lastWritten: ""

    readonly property var apps: DesktopEntries.applications.values
    readonly property string trimmed: root.query.trim()
    readonly property bool commandMode: root.trimmed.startsWith(">")
    readonly property var results: root.compute()

    function norm(value) { return String(value || "").toLowerCase(); }

    function score(entry, q) {
        const name = root.norm(entry.name);
        let s = -1;
        if (q === "") {
            s = 100;
        } else if (name === q) {
            s = 1000;
        } else if (name.startsWith(q)) {
            s = 850;
        } else if (name.split(/[\s\-_.]+/).some(w => w.startsWith(q))) {
            s = 750;
        } else if (name.includes(q)) {
            s = 620;
        } else if (root.norm(entry.genericName).includes(q)) {
            s = 420;
        } else if (root.norm(entry.comment).includes(q)) {
            s = 340;
        } else if ((entry.keywords || []).some(k => root.norm(k).includes(q))) {
            s = 300;
        } else if ((entry.categories || []).some(c => root.norm(c).includes(q))) {
            s = 220;
        } else if (root.norm(entry.execString).includes(q)) {
            s = 150;
        }
        if (s < 0) return -1;
        return s + Math.min(root.usage[entry.id] || 0, 60);
    }

    readonly property var actions: [
        { id: "lock", name: "Lock session", hint: "PAM", glyph: "lock" },
        { id: "game", name: "Game overlay", hint: "widgets", glyph: "sports_esports" },
        { id: "dashboard", name: "Dashboard", hint: "tabs", glyph: "dashboard" },
        { id: "overview", name: "Overview", hint: "all windows", glyph: "grid_view" },
        { id: "wallpaper", name: "Wallpapers", hint: "carousel", glyph: "wallpaper" },
        { id: "randomwall", name: "Random wallpaper", hint: "awww + matugen", glyph: "shuffle" },
        { id: "settings", name: "Settings", hint: "theme · appearance", glyph: "settings" },
        { id: "emoji", name: "Emoji picker", hint: "copy & paste", glyph: "mood" },
        { id: "clipboard", name: "Clipboard history", hint: "cliphist", glyph: "content_paste" },
        { id: "setup", name: "First-time setup", hint: "welcome", glyph: "rocket_launch" },
        { id: "power", name: "Power menu", hint: "lock · reboot", glyph: "power_settings_new" },
        { id: "cheatsheet", name: "Cheat sheet", hint: "all keybinds", glyph: "keyboard" },
        { id: "night", name: "Night light", hint: "hyprsunset", glyph: "dark_mode" }
    ]

    function setMode(mode) {
        root.mode = mode;
        root.query = "";
        root.selected = 0;
        Clipboard.active = mode === "clipboard";
        if (mode === "clipboard") Clipboard.refresh();
        if (mode === "emoji") Emoji.search("");
    }

    function compute() {
        if (root.mode === "emoji") return Emoji.search(root.query);
        if (root.mode === "clipboard") return Clipboard.filtered(root.query);

        const q = root.norm(root.trimmed);
        const out = [];

        if (q.startsWith(">")) {
            const cmd = root.trimmed.slice(1).trim();
            out.push({
                kind: "command",
                id: "__run__",
                name: cmd ? "Run “" + cmd + "”" : "Run shell command…",
                hint: "bash -c",
                glyph: "terminal",
                command: cmd
            });
            const cq = cmd.toLowerCase();
            root.actions.forEach(a => {
                if (cq === "" || root.norm(a.id).includes(cq) || root.norm(a.name).includes(cq))
                    out.push(Object.assign({ kind: "action" }, a));
            });
            return out;
        }

        const list = [];
        root.apps.forEach(entry => {
            const s = root.score(entry, q);
            if (s >= 0) list.push({ entry: entry, score: s });
        });
        list.sort((a, b) => b.score - a.score || root.norm(a.entry.name).localeCompare(root.norm(b.entry.name)));

        list.slice(0, 24).forEach(item => {
            out.push({
                kind: "app",
                id: item.entry.id,
                entry: item.entry,
                name: item.entry.name,
                hint: item.entry.genericName || item.entry.comment || ""
            });
        });
        return out;
    }

    function clear() {
        root.query = "";
        root.selected = 0;
    }

    function setSelected(index) {
        if (root.results.length === 0) {
            root.selected = 0;
            return;
        }
        root.selected = Math.max(0, Math.min(root.results.length - 1, index));
    }

    function move(delta) { root.setSelected(root.selected + delta); }

    function activate(item) {
        const target = item || root.results[root.selected];
        if (!target) return;
        if (target.kind === "command") {
            const cmd = String(target.command || "").trim();
            if (cmd) Quickshell.execDetached(["bash", "-c", cmd]);
            root.close();
            return;
        }
        if (target.kind === "action") {
            root.runAction(target.id);
            return;
        }
        if (target.kind === "app") root.launch(target.entry);
        if (target.kind === "emoji") {
            root.copyEmoji(target.value);
            root.close();
            return;
        }
        if (target.kind === "clip") {
            Clipboard.copy(target.entry);
            root.close();
            return;
        }
    }

    function launch(entry) {
        if (!entry) return;
        if (entry.runInTerminal) {
            const term = Quickshell.env("TERMINAL") || "kitty";
            Quickshell.execDetached([term, "-e"].concat(entry.command));
        } else {
            entry.execute();
        }
        const next = Object.assign({}, root.usage);
        next[entry.id] = (next[entry.id] || 0) + 1;
        root.usage = next;
        root.scheduleSave();
        root.close();
    }

    function runAction(id) {
        switch (id) {
        case "lock":
            Lock.lock();
            break;
        case "game":
            ShellState.gameOpen = !ShellState.gameOpen;
            break;
        case "dashboard":
            ShellState.toggleDashboard();
            break;
        case "overview":
            ShellState.setOverview(true);
            break;
        case "wallpaper":
            ShellState.setWallpaperOpen(true);
            break;
        case "randomwall":
            Wallpaper.random();
            break;
        case "settings":
            ShellState.setSettings(true);
            break;
        case "emoji":
            root.setMode("emoji");
            ShellState.setLauncher(true);
            return;
        case "clipboard":
            root.setMode("clipboard");
            ShellState.setLauncher(true);
            return;
        case "setup":
            ShellState.setSetupOpen(true);
            break;
        case "power":
            ShellState.setPowerMenu(true);
            break;
        case "cheatsheet":
            ShellState.setCheatsheet(true);
            break;
        case "night":
            NightLight.toggle();
            break;
        }
        root.close();
    }

    function close() {
        Clipboard.active = false;
        ShellState.setLauncher(false);
        root.clear();
    }

    function copyEmoji(value) {
        Quickshell.execDetached(["bash", "-c",
            "printf %s \"$1\" | wl-copy; command -v wtype >/dev/null 2>&1 && { sleep 0.15; wtype -- \"$1\"; }",
            "_", String(value)]);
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
                if (d && d.usage && typeof d.usage === "object") root.usage = d.usage;
            } catch (e) {}
        }
        root.loaded = true;
        root.lastWritten = text;
    }

    function _save() {
        if (!root.loaded) return;
        const payload = JSON.stringify({ version: 1, usage: root.usage }, null, 2);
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
            if (root.loaded && code === 0) root.scheduleSave();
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
        interval: 400
        onTriggered: root._save()
    }
}
