pragma Singleton

import QtQuick
import "../theme"

// Состояние оболочки, общее для панелей (не путать с настройками).
Item {
    id: root

    property bool sidebarOpen: false
    property bool dashboardOpen: false
    property bool launcherOpen: false
    property bool settingsOpen: false
    property string settingsGroup: "appearance"
    property bool calendarCollapsed: false
    property bool widgetsEditing: false
    property bool overviewOpen: false
    property bool wallpaperOpen: false
    property bool setupOpen: false
    property bool widgetPickerOpen: false
    property bool powerMenuOpen: false
    property string popup: ""
    property bool cheatsheetOpen: false
    property bool gameOpen: false
    property bool browserOpen: false
    property bool browserPinned: false
    property bool desktopMenuOpen: false
    property real desktopMenuX: 0
    property real desktopMenuY: 0

    function openDesktopMenu(x, y) {
        root.desktopMenuX = x;
        root.desktopMenuY = y;
        root.desktopMenuOpen = true;
    }
    function closeDesktopMenu() { root.desktopMenuOpen = false; }

    // geometry, пока без файла настроек (фаза 8 подключит schema)
    property int frameThickness: Tokens.frameThickness
    property int frameRadius: Tokens.frameRadius
    property string barMode: "full" // full | island
    property bool barWorkspaces: true
    property bool barActiveWindow: true
    property bool barLauncher: true
    property bool barSettings: true
    property bool barPower: true
    property bool barWifi: true
    property bool barBluetooth: true
    property bool barOverlay: true
    property bool barGameMode: true
    property bool barNightLight: true
    property bool barVolume: true
    property bool barNotifications: true
    property bool barBattery: true
    property int sidebarWidth: Tokens.sidebarWidth
    property string sidebarSide: "left"
    property bool sidebarCalendar: true
    property bool sidebarMedia: true
    property bool sidebarNotifications: true
    property bool sidebarToggles: true
    property string wallpaperTransition: "grow"
    property int wallpaperFps: 120
    property real wallpaperDuration: 1.0

    function toggleBarMode() { root.barMode = root.barMode === "island" ? "full" : "island"; }

    function toggleSidebar() { root.sidebarOpen = !root.sidebarOpen; }
    function setSidebar(v) { root.sidebarOpen = v; }

    function toggleDashboard() { root.dashboardOpen = !root.dashboardOpen; }
    function setDashboard(v) {
        root.dashboardOpen = v;
        if (v) root.popup = "";
        if (v) root.powerMenuOpen = false;
        if (v) {
            root.settingsOpen = false;
            root.launcherOpen = false;
            root.overviewOpen = false;
            root.setupOpen = false;
            root.widgetPickerOpen = false;
        }
    }

    function toggleLauncher() { root.setLauncher(!root.launcherOpen); }
    function setLauncher(v) {
        root.launcherOpen = v;
        if (v) root.popup = "";
        if (v) root.powerMenuOpen = false;
        if (v) {
            root.settingsOpen = false;
            root.dashboardOpen = false;
            root.overviewOpen = false;
            root.setupOpen = false;
            root.widgetPickerOpen = false;
        }
    }

    function toggleOverview() { root.setOverview(!root.overviewOpen); }
    function setOverview(v) {
        root.overviewOpen = v;
        if (v) root.popup = "";
        if (v) root.powerMenuOpen = false;
        if (v) {
            root.launcherOpen = false;
            root.settingsOpen = false;
            root.dashboardOpen = false;
            root.gameOpen = false;
            root.wallpaperOpen = false;
        }
    }

    function setSetupOpen(v) {
        root.setupOpen = v;
        if (v) root.popup = "";
        if (v) root.powerMenuOpen = false;
        if (v) {
            root.launcherOpen = false;
            root.settingsOpen = false;
            root.dashboardOpen = false;
            root.overviewOpen = false;
            root.wallpaperOpen = false;
        }
    }

    function setCheatsheet(v) {
        root.cheatsheetOpen = v;
        if (v) {
            root.popup = "";
            root.powerMenuOpen = false;
            root.settingsOpen = false;
            root.launcherOpen = false;
            root.dashboardOpen = false;
            root.overviewOpen = false;
            root.wallpaperOpen = false;
            root.setupOpen = false;
            root.widgetPickerOpen = false;
        }
    }

    function togglePopup(name) { root.setPopup(root.popup === name ? "" : name); }
    function setPopup(name) {
        root.popup = name;
        if (name) root.powerMenuOpen = false;
    }
    function closePopup() { root.popup = ""; }

    function togglePowerMenu() { root.setPowerMenu(!root.powerMenuOpen); }
    function setPowerMenu(v) {
        root.powerMenuOpen = v;
        if (v) {
            root.popup = "";
            root.launcherOpen = false;
            root.settingsOpen = false;
            root.dashboardOpen = false;
            root.overviewOpen = false;
            root.wallpaperOpen = false;
            root.setupOpen = false;
            root.widgetPickerOpen = false;
        }
    }

    function setWidgetPicker(v) {
        root.widgetPickerOpen = v;
        if (v) root.popup = "";
        if (v) root.powerMenuOpen = false;
        if (v) {
            root.widgetsEditing = true;
            root.settingsOpen = false;
            root.launcherOpen = false;
            root.dashboardOpen = false;
            root.overviewOpen = false;
            root.wallpaperOpen = false;
            root.setupOpen = false;
        }
    }

    function toggleWallpapers() { root.setWallpaperOpen(!root.wallpaperOpen); }
    function setWallpaperOpen(v) {
        root.wallpaperOpen = v;
        if (v) root.popup = "";
        if (v) root.powerMenuOpen = false;
        if (v) {
            root.launcherOpen = false;
            root.settingsOpen = false;
            root.dashboardOpen = false;
            root.overviewOpen = false;
            root.setupOpen = false;
            root.widgetPickerOpen = false;
        }
    }

    function toggleSettings() { root.setSettings(!root.settingsOpen); }
    function setSettings(v) {
        root.settingsOpen = v;
        if (v) root.popup = "";
        if (v) root.powerMenuOpen = false;
        if (v) {
            root.launcherOpen = false;
            root.dashboardOpen = false;
            root.overviewOpen = false;
            root.wallpaperOpen = false;
        }
    }
    function openSettings(group) {
        if (group) root.settingsGroup = group;
        root.setSettings(true);
    }

}
