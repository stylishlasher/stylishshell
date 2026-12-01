pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Эмодзи для лаунчера: [emoji, name, category, keywords] из assets/emoji.json.
Item {
    id: root

    property var items: []
    property bool loaded: false

    function search(query) {
        const q = String(query || "").trim().toLowerCase();
        if (!q) {
            return root.items.slice(0, 60).map(e => ({
                kind: "emoji", id: e[0], name: e[1], hint: e[2], glyph: e[0], value: e[0]
            }));
        }
        const out = [];
        root.items.forEach(e => {
            const name = String(e[1] || "").toLowerCase();
            const cat = String(e[2] || "").toLowerCase();
            const kw = String(e[3] || "").toLowerCase();
            let score = -1;
            if (name === q) score = 100;
            else if (name.startsWith(q)) score = 80;
            else if (name.indexOf(q) >= 0) score = 60;
            else if (kw.split(/\s+/).some(w => w.startsWith(q))) score = 45;
            else if (kw.indexOf(q) >= 0) score = 30;
            else if (cat.indexOf(q) >= 0) score = 20;
            if (score < 0) return;
            out.push({ kind: "emoji", id: e[0], name: e[1], hint: e[2], glyph: e[0], value: e[0], score: score });
        });
        out.sort((a, b) => b.score - a.score || a.name.localeCompare(b.name));
        return out.slice(0, 60);
    }

    FileView {
        id: file
        path: Quickshell.shellPath("assets/emoji.json")
        blockLoading: true
        printErrors: false
        onLoaded: {
            try {
                const data = JSON.parse(file.text());
                if (Array.isArray(data)) root.items = data;
            } catch (e) {}
            root.loaded = true;
        }
    }
}
