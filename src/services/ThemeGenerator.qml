pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import "../theme"
import "../theme/palette.js" as Palette

// matugen-пайплайн: обои → M3-роли → palette.json.
// Шелл никогда не перезапускается при смене цвета; MaterialTheme подхватывает файл.
Item {
    id: root

    readonly property string stateDir: (Quickshell.env("XDG_STATE_HOME") || (Quickshell.env("HOME") + "/.local/state")) + "/stylishshell"
    readonly property string palettePath: root.stateDir + "/palette.json"

    // Для разработки: STYLISHSHELL_WALLPAPER=/path/to/wall.jpg qs -p src
    property string wallpaper: Quickshell.env("STYLISHSHELL_WALLPAPER") || ""
    property string source: "matugen"
    property string preset: "signal"
    property string accent: "#c6cc79"
    property string mode: "dark"
    property string schemeType: "scheme-tonal-spot"
    property real contrast: 0

    property bool running: false
    property bool queued: false
    property string lastError: ""
    property string lastKey: ""

    function currentKey() {
        return [root.wallpaper, root.mode, root.schemeType, root.contrast, root.source, root.preset, root.accent].join("|");
    }

    // key остаётся для чтения снаружи, но внутри всегда считаем currentKey():
    // биндинг key может обновиться позже обработчика onModeChanged.
    readonly property string key: root.currentKey()

    function schedule() {
        if (root.source !== "manual" && !root.wallpaper) return;
        if (root.currentKey() === root.lastKey) return;
        debounce.restart();
    }

    function run() {
        if (root.source === "manual") {
            root.lastKey = root.currentKey();
            root.running = false;
            root.queued = false;
            const json = JSON.stringify(Palette.build(root.accent, root.mode !== "light"), null, 2);
            manualFile.setText(json);
            MaterialTheme.markGenerated();
            return;
        }
        if (!root.wallpaper) return;
        if (root.running) {
            root.queued = true;
            return;
        }
        root.lastKey = root.currentKey();
        root.lastError = "";
        root.running = true;
        generator.command = [
            "bash", "-c",
            'mkdir -p "$1" || exit 1; tmp="$2.tmp.$$"; ' +
            'if nice -n 15 matugen image "$3" -m "$4" -t "$5" --contrast "$6" --prefer saturation -j hex > "$tmp"; then ' +
            '  mv -f "$tmp" "$2"; else rm -f "$tmp"; exit 1; fi',
            "_", root.stateDir, root.palettePath, root.wallpaper, root.mode, root.schemeType, String(root.contrast)
        ];
        generator.running = true;
    }

    onWallpaperChanged: root.schedule()
    onModeChanged: root.schedule()
    onSourceChanged: root.schedule()
    onPresetChanged: root.schedule()
    onAccentChanged: root.schedule()
    onSchemeTypeChanged: root.schedule()
    onContrastChanged: root.schedule()
    Component.onCompleted: root.schedule()

    Timer {
        id: debounce
        interval: 250
        onTriggered: root.run()
    }

    FileView {
        id: manualFile
        path: root.palettePath
        blockLoading: true
        printErrors: false
    }

    Process {
        id: generator
        running: false
        stderr: StdioCollector {
            onStreamFinished: {
                const text = this.text.trim();
                if (text) root.lastError = text;
            }
        }
        onExited: (code, status) => {
            root.running = false;
            if (code === 0) {
                MaterialTheme.markGenerated();
            } else if (!root.lastError) {
                root.lastError = "matugen exited with code " + code;
            }
            if (root.queued) {
                root.queued = false;
                Qt.callLater(root.run);
            }
        }
    }
}
