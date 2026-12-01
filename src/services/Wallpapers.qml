pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import "."

// Обои из rice-walls (DSH): готовые превью, live-обои, текущая.
Item {
    id: root

    property var walls: []
    property string current: ""
    property string query: ""
    property string kind: "all" // all | pics | live
    property bool loaded: false

    readonly property var shown: {
        const q = root.query.trim().toLowerCase();
        return root.walls.filter(w => {
            if (root.kind === "pics" && w.live === true) return false;
            if (root.kind === "live" && w.live !== true) return false;
            return q === "" || String(w.name || "").toLowerCase().indexOf(q) >= 0;
        });
    }

    function refresh() { if (!list.running) list.running = true; }

    function apply(path) {
        if (!path) return;
        Wallpaper.apply(path);
    }

    function random() {
        if (root.shown.length === 0) return;
        const pick = root.shown[Math.floor(Math.random() * root.shown.length)];
        root.apply(pick.path);
    }

    function currentIndex() {
        for (let i = 0; i < root.shown.length; i++) {
            if (root.shown[i].path === root.current) return i;
        }
        return 0;
    }

    Component.onCompleted: root.refresh()

    Process {
        id: list
        command: ["bash", "-c",
            'if [ -x "$HOME/.local/bin/rice-walls" ]; then "$HOME/.local/bin/rice-walls" list; else echo "{}"; fi']
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const data = JSON.parse(this.text);
                    if (Array.isArray(data.walls) && data.walls.length > 0) {
                        root.walls = data.walls;
                        root.current = data.current || "";
                    } else {
                        root.walls = Wallpaper.list.map(p => ({ path: p, thumb: p, name: Wallpaper.fileName(p), live: false }));
                        root.current = Wallpaper.current;
                    }
                } catch (e) {
                    root.walls = Wallpaper.list.map(p => ({ path: p, thumb: p, name: Wallpaper.fileName(p), live: false }));
                    root.current = Wallpaper.current;
                }
                root.loaded = true;
            }
        }
    }
}
