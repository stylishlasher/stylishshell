pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import "../theme"
import "../settings/schema.js" as Schema
import "../theme/palette.js" as Palette

// Настройки: схема + живые значения + атомарная запись в state.
// UI в panels/Settings.qml генерируется из Schema.schema.
Item {
    id: root

    readonly property string stateDir: (Quickshell.env("XDG_STATE_HOME") || (Quickshell.env("HOME") + "/.local/state")) + "/stylishshell"
    readonly property string filePath: root.stateDir + "/settings.json"
    readonly property int schemaVersion: 1

    readonly property var schema: Schema.schema
    readonly property var groups: Schema.groups

    property var values: Schema.defaults()
    property bool loaded: false
    property bool firstRun: false
    property bool applying: false
    property string lastWritten: ""

    function coerce(key, value) {
        const entry = Schema.entry(key);
        if (!entry) return value;
        if (entry.type === "bool") return !!value;
        if (entry.type === "int") return Math.round(Schema.clamp(Number(value), entry.min, entry.max));
        if (entry.type === "float") {
            const raw = Schema.clamp(Number(value), entry.min, entry.max);
            const snapped = Math.round(raw / entry.step) * entry.step;
            return Math.round(snapped * 100) / 100;
        }
        if (entry.type === "enum") return entry.values.indexOf(value) >= 0 ? value : entry.default;
        if (entry.type === "color") return /^#[0-9a-fA-F]{6}$/.test(String(value)) ? String(value) : entry.default;
        return value;
    }

    function get(key) {
        const value = root.values[key];
        if (value !== undefined) return value;
        const entry = Schema.entry(key);
        return entry ? entry.default : undefined;
    }

    function set(key, value) {
        const next = Object.assign({}, root.values);
        next[key] = root.coerce(key, value);
        if (key === "appearance.preset") {
            next["appearance.accent"] = Palette.accentFor(next[key]);
            next["appearance.source"] = "manual";
        }
        if (key === "appearance.accent") {
            next["appearance.source"] = "manual";
        }
        if (next[key] === root.values[key]) return;
        root.values = next;
        root.applyAll();
        root.scheduleSave();
    }

    function forGroup(group) { return Schema.forGroup(group); }

    function labelFor(key, value) {
        if (key === "appearance.scheme") return String(value).replace(/^scheme-/, "").replace(/-/g, " ");
        if (key === "appearance.preset") return String(value).charAt(0).toUpperCase() + String(value).slice(1);
        return String(value);
    }

    function resetGroup(group) {
        const next = Object.assign({}, root.values);
        Schema.forGroup(group).forEach(entry => { next[entry.key] = entry.default; });
        root.values = next;
        root.applyAll();
        root.scheduleSave();
    }

    function applyAll() {
        root.applying = true;
        ThemeGenerator.source = root.get("appearance.source");
        ThemeGenerator.preset = root.get("appearance.preset");
        ThemeGenerator.accent = root.get("appearance.accent");
        ThemeGenerator.mode = root.get("appearance.mode");
        ThemeGenerator.schemeType = root.get("appearance.scheme");
        ThemeGenerator.contrast = root.get("appearance.contrast");
        Festive.enabled = root.get("appearance.festive");
        ShellState.frameThickness = root.get("frame.thickness");
        ShellState.frameRadius = root.get("frame.radius");
        ShellState.barMode = root.get("bar.mode");
        ShellState.barWorkspaces = root.get("bar.showWorkspaces");
        ShellState.barActiveWindow = root.get("bar.showActiveWindow");
        ShellState.barLauncher = root.get("bar.launcher");
        ShellState.barSettings = root.get("bar.settings");
        ShellState.barPower = root.get("bar.power");
        ShellState.barWifi = root.get("bar.wifi");
        ShellState.barBluetooth = root.get("bar.bluetooth");
        ShellState.barOverlay = root.get("bar.overlay");
        ShellState.barGameMode = root.get("bar.gameMode");
        ShellState.barNightLight = root.get("bar.nightLight");
        ShellState.barVolume = root.get("bar.volume");
        ShellState.barNotifications = root.get("bar.notifications");
        ShellState.barBattery = root.get("bar.battery");
        ShellState.sidebarSide = root.get("sidebar.side");
        ShellState.sidebarWidth = root.get("sidebar.width");
        ShellState.sidebarCalendar = root.get("sidebar.calendar");
        ShellState.sidebarMedia = root.get("sidebar.media");
        ShellState.sidebarNotifications = root.get("sidebar.notifications");
        ShellState.sidebarToggles = root.get("sidebar.toggles");
        ShellState.wallpaperTransition = root.get("wallpaper.transition");
        ShellState.wallpaperFps = root.get("wallpaper.fps");
        ShellState.wallpaperDuration = root.get("wallpaper.duration");
        Notifications.dnd = root.get("notifications.dnd");
        Motion.reduce = root.get("motion.reduce");
        Motion.speed = root.get("motion.speed");
        root.applying = false;
    }

    function sync(key, value) {
        if (!root.loaded || root.applying) return;
        if (root.values[key] === value) return;
        const next = Object.assign({}, root.values);
        next[key] = root.coerce(key, value);
        root.values = next;
        root.scheduleSave();
    }

    function scheduleSave() {
        if (!root.loaded) return;
        saveTimer.restart();
    }

    function _load() {
        let text = "";
        try { text = file.text(); } catch (e) { text = ""; }
        const merged = Schema.defaults();
        if (text && text.length > 1) {
            try {
                const data = JSON.parse(text);
                const stored = data && data.values ? data.values : {};
                Object.keys(merged).forEach(key => {
                    if (stored[key] !== undefined) merged[key] = root.coerce(key, stored[key]);
                });
            } catch (e) {}
        }
        root.values = merged;
        root.loaded = true;
        root.lastWritten = text;
        root.firstRun = text.length <= 1;
        root.applyAll();
        root.scheduleSave();
        if (root.firstRun) ShellState.setSetupOpen(true);
    }

    function _save() {
        if (!root.loaded) return;
        const payload = JSON.stringify({
            version: root.schemaVersion,
            values: root.values
        }, null, 2);
        if (payload === root.lastWritten) return;
        root.lastWritten = payload;
        file.setText(payload);
    }

    Connections {
        target: ShellState
        function onBarModeChanged() { root.sync("bar.mode", ShellState.barMode); }
        function onFrameThicknessChanged() { root.sync("frame.thickness", ShellState.frameThickness); }
        function onFrameRadiusChanged() { root.sync("frame.radius", ShellState.frameRadius); }
        function onBarWorkspacesChanged() { root.sync("bar.showWorkspaces", ShellState.barWorkspaces); }
        function onBarActiveWindowChanged() { root.sync("bar.showActiveWindow", ShellState.barActiveWindow); }
        function onBarLauncherChanged() { root.sync("bar.launcher", ShellState.barLauncher); }
        function onBarSettingsChanged() { root.sync("bar.settings", ShellState.barSettings); }
        function onBarPowerChanged() { root.sync("bar.power", ShellState.barPower); }
        function onBarWifiChanged() { root.sync("bar.wifi", ShellState.barWifi); }
        function onBarBluetoothChanged() { root.sync("bar.bluetooth", ShellState.barBluetooth); }
        function onBarOverlayChanged() { root.sync("bar.overlay", ShellState.barOverlay); }
        function onBarGameModeChanged() { root.sync("bar.gameMode", ShellState.barGameMode); }
        function onBarNightLightChanged() { root.sync("bar.nightLight", ShellState.barNightLight); }
        function onBarVolumeChanged() { root.sync("bar.volume", ShellState.barVolume); }
        function onBarNotificationsChanged() { root.sync("bar.notifications", ShellState.barNotifications); }
        function onBarBatteryChanged() { root.sync("bar.battery", ShellState.barBattery); }
        function onSidebarSideChanged() { root.sync("sidebar.side", ShellState.sidebarSide); }
        function onSidebarWidthChanged() { root.sync("sidebar.width", ShellState.sidebarWidth); }
        function onSidebarCalendarChanged() { root.sync("sidebar.calendar", ShellState.sidebarCalendar); }
        function onSidebarMediaChanged() { root.sync("sidebar.media", ShellState.sidebarMedia); }
        function onSidebarNotificationsChanged() { root.sync("sidebar.notifications", ShellState.sidebarNotifications); }
        function onSidebarTogglesChanged() { root.sync("sidebar.toggles", ShellState.sidebarToggles); }
        function onWallpaperTransitionChanged() { root.sync("wallpaper.transition", ShellState.wallpaperTransition); }
        function onWallpaperFpsChanged() { root.sync("wallpaper.fps", ShellState.wallpaperFps); }
        function onWallpaperDurationChanged() { root.sync("wallpaper.duration", ShellState.wallpaperDuration); }
    }

    Connections {
        target: ThemeGenerator
        function onModeChanged() { root.sync("appearance.mode", ThemeGenerator.mode); }
        function onSourceChanged() { root.sync("appearance.source", ThemeGenerator.source); }
        function onPresetChanged() { root.sync("appearance.preset", ThemeGenerator.preset); }
        function onAccentChanged() { root.sync("appearance.accent", ThemeGenerator.accent); }
        function onSchemeTypeChanged() { root.sync("appearance.scheme", ThemeGenerator.schemeType); }
        function onContrastChanged() { root.sync("appearance.contrast", ThemeGenerator.contrast); }
    }

    Connections {
        target: Motion
        ignoreUnknownSignals: true
        function onReduceChanged() { root.sync("motion.reduce", Motion.reduce); }
        function onSpeedChanged() { root.sync("motion.speed", Motion.speed); }
    }

    Connections {
        target: Festive
        function onEnabledChanged() { root.sync("appearance.festive", Festive.enabled); }
    }

    Connections {
        target: Notifications
        function onDndChanged() { root.sync("notifications.dnd", Notifications.dnd); }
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
        interval: 350
        onTriggered: root._save()
    }
}
