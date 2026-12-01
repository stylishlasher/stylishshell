pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// История буфера через cliphist (тот же watcher, что у rice).
Item {
    id: root

    property var entries: []
    property bool loaded: false
    property bool active: false

    function refresh() { if (!list.running) list.running = true; }

    function copy(entry) {
        if (!entry) return;
        if (entry.mime) copyProc.command = ["bash", "-c", 'cliphist decode "$1" | wl-copy --type "$2"', "_", String(entry.id), entry.mime];
        else copyProc.command = ["bash", "-c", 'cliphist decode "$1" | wl-copy', "_", String(entry.id)];
        copyProc.running = true;
    }

    function filtered(query) {
        const q = String(query || "").trim().toLowerCase();
        const source = q === ""
            ? root.entries
            : root.entries.filter(e => String(e.preview || "").toLowerCase().indexOf(q) >= 0);
        return source.slice(0, 60).map(e => {
            const binary = /^\[\[ binary data/.test(e.preview);
            return {
                kind: "clip",
                id: String(e.id),
                name: binary ? "image · " + e.preview.replace(/^\[\[ binary data /, "").replace(/ \]\]$/, "") : e.preview,
                hint: binary ? "image" : "clipboard",
                entry: e
            };
        });
    }

    Timer {
        running: root.active
        interval: 1500
        repeat: true
        onTriggered: root.refresh()
    }

    Process {
        id: list
        command: ["bash", "-c", "cliphist list 2>/dev/null | head -120"]
        stdout: StdioCollector {
            onStreamFinished: {
                const out = [];
                this.text.split("\n").forEach(line => {
                    const i = line.indexOf("\t");
                    if (i <= 0) return;
                    const preview = line.slice(i + 1);
                    let mime = "";
                    const m = preview.match(/binary data .*?\b(png|jpe?g|webp|gif)\b/);
                    if (m) mime = "image/" + (m[1] === "jpg" ? "jpeg" : m[1]);
                    out.push({ id: line.slice(0, i), preview: preview, mime: mime });
                });
                root.entries = out;
                root.loaded = true;
            }
        }
    }

    Process {
        id: copyProc
        command: ["bash", "-c", "true"]
    }
}
