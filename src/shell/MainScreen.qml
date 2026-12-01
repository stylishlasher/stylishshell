import QtQuick
import Quickshell
import "../layout"
import "../panels"
import "../widgets"
import "../game"

// Один экран SIGNAL: Frame + Sidebar + Bar. Порядок создания задаёт z-order:
// бар создаётся последним и остаётся поверх верхней части сайдбара.
Scope {
    id: root

    property var screenData: null

    ShellLayout {
        id: layout
        screen: root.screenData
    }

    SnowLayer {
        screenData: root.screenData
        layout: layout
    }

    WidgetHost {
        screenData: root.screenData
        layout: layout
    }

    Frame {
        screenData: root.screenData
        layout: layout
    }

    Bar {
        screenData: root.screenData
        layout: layout
    }

    // Сайдбар создаётся после бара: он выше по z-order и сливается с ним
    // в непрерывный L-образный монолит.
    Sidebar {
        screenData: root.screenData
        layout: layout
    }

    Dashboard {
        screenData: root.screenData
        layout: layout
    }

    GameOverlay {
        screenData: root.screenData
        layout: layout
    }

    DesktopMenu {
        screenData: root.screenData
        layout: layout
    }

    SettingsWindow {
        screenData: root.screenData
        layout: layout
    }

    WallpaperPicker {
        screenData: root.screenData
        layout: layout
    }

    WidgetPicker {
        screenData: root.screenData
        layout: layout
    }

    PowerMenu {
        screenData: root.screenData
        layout: layout
    }

    StatusPopup {
        screenData: root.screenData
        layout: layout
    }

    CheatSheet {
        screenData: root.screenData
        layout: layout
    }

    SetupWindow {
        screenData: root.screenData
        layout: layout
    }

    // Лаунчер создаётся последним: он должен быть выше бара, дашборда и меню.
    LauncherWindow {
        screenData: root.screenData
        layout: layout
    }

    OverviewWindow {
        screenData: root.screenData
        layout: layout
    }
}
