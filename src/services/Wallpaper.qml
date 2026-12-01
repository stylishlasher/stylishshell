pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import "."

// Обои: случайный выбор из папки и запуск awww + matugen.
Item {
    id: root

    readonly property string dir: Quickshell.env("STYLISHSHELL_WALLPAPER_DIR")
        || (Quickshell.env("HOME") + "/Pictures/Wallpapers")
    property bool available: false
    property string current: ""
    property string error: ""
    property bool busy: false
    property var list: []

    function random() {
        if (root.busy) return;
        root.busy = true;
        pick.command = ["bash", "-c",
            'find "$1" -maxdepth 1 -type f \\( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" -o -iname "*.webp" \\) -print | shuf -n 1',
            "_", root.dir];
        pick.running = true;
    }

    function apply(path) {
        if (!path) return;
        root.current = path;
        const type = ShellState.wallpaperTransition || "grow";
        const args = [
            "awww", "img", path,
            "--transition-type", type,
            "--transition-duration", String(ShellState.wallpaperDuration || 1),
            "--transition-fps", String(ShellState.wallpaperFps || 120)
        ];
        if (type === "wipe" || type === "wave") args.push("--transition-angle", "45");
        applyProc.command = args;
        applyProc.running = true;
        ThemeGenerator.wallpaper = path;
        ThemeGenerator.schedule();
    }

    function refresh() {
        scan.command = ["bash", "-c",
            'find "$1" -maxdepth 1 -type f \\( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" -o -iname "*.webp" \\) -print | sort',
            "_", root.dir];
        scan.running = true;
    }

    function fileName(path) {
        const parts = String(path || "").split("/");
        return parts.length ? parts[parts.length - 1] : "";
    }

    Component.onCompleted: { detect.running = true; query.running = true; root.refresh(); }

    Process {
        id: scan
        stdout: StdioCollector {
            onStreamFinished: {
                const lines = this.text.split("\n").map(l => l.trim()).filter(l => l.length > 0);
                root.list = lines;
            }
        }
    }

    // Подхватить текущие обои, даже если shell запущен без STYLISHSHELL_WALLPAPER.
    Process {
        id: query
        command: ["awww", "query"]
        stdout: StdioCollector {
            onStreamFinished: {
                const m = this.text.match(/image:\s*(\S.*)/);
                if (m && m[1]) {
                    const path = m[1].trim().replace(/\s+$/, "");
                    if (path) {
                        root.current = path;
                        if (!ThemeGenerator.wallpaper) ThemeGenerator.wallpaper = path;
                    }
                }
            }
        }
    }

    Process {
        id: detect
        command: ["bash", "-c", "command -v awww >/dev/null && [ -d \"$1\" ]", "_", root.dir]
        onExited: (code, status) => root.available = code === 0
    }

    Process {
        id: pick
        stdout: StdioCollector {
            onStreamFinished: {
                const path = this.text.trim();
                if (path) root.apply(path);
                else root.error = "no wallpapers in " + root.dir;
                root.busy = false;
            }
        }
        onExited: (code, status) => {
            if (code !== 0) { root.error = "wallpaper picker failed"; root.busy = false; }
        }
    }

    Process {
        id: applyProc
        stderr: StdioCollector {
            onStreamFinished: if (this.text.trim()) root.error = this.text.trim()
        }
    }
}
