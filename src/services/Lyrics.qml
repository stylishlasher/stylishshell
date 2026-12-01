pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Текст песни из lrclib.net, синхронизированный с MPRIS position.
Item {
    id: root

    property bool active: false
    property bool dashboardActive: false
    property bool instrumental: false
    property bool loading: false
    property bool ok: false
    property string error: ""
    property string trackKey: ""
    property var lines: []       // [{ t, text }]
    property var plainLines: []
    property string plain: ""
    property string source: ""

    readonly property string currentLine: {
        const list = root.lines;
        if (!list.length) return root.plainLines.length ? root.plainLines[0] : "";
        let text = "";
        for (let i = 0; i < list.length; i++) {
            if (list[i].t <= Media.position + 0.15) text = list[i].text;
            else break;
        }
        return text;
    }

    readonly property string nextLine: {
        const list = root.lines;
        if (!list.length) return "";
        for (let i = 0; i < list.length; i++)
            if (list[i].t > Media.position + 0.15) return list[i].text;
        return "";
    }

    readonly property var _list: root.lines.length ? root.lines.map(l => l.text) : root.plainLines
    readonly property int currentIndex: {
        if (root.lines.length) {
            let idx = 0;
            for (let i = 0; i < root.lines.length; i++) {
                if (root.lines[i].t <= Media.position + 0.15) idx = i;
                else break;
            }
            return idx;
        }
        if (root.plainLines.length) {
            const p = Media.progress();
            return Math.max(0, Math.min(root.plainLines.length - 1, Math.floor(p * root.plainLines.length)));
        }
        return -1;
    }
    readonly property int _windowStart: {
        const n = root._list.length;
        if (n <= 7) return 0;
        return Math.max(0, Math.min(n - 7, root.currentIndex - 2));
    }
    readonly property var displayLines: root._list.slice(root._windowStart, root._windowStart + 7)
    readonly property int displayActive: root.currentIndex < 0 ? -1 : root.currentIndex - root._windowStart

    function refresh() {
        if (!root.active && !root.dashboardActive) return;
        const title = Media.title || "";
        const artist = Media.artist || "";
        if (!title) return;
        const key = artist + "|" + title;
        if (key === root.trackKey && (root.ok || root.instrumental)) return;
        root.trackKey = key;
        root.loading = true;
        root.error = "";
        root.instrumental = false;
        root.lines = [];
        root.plainLines = [];
        root.plain = "";
        const url = "https://lrclib.net/api/search?artist_name=" + encodeURIComponent(artist)
            + "&track_name=" + encodeURIComponent(title);
        lyricsProc.command = ["curl", "-s", "-A", "stylishshell/1.0", "--max-time", "15", url];
        lyricsProc.running = true;
    }

    function _apply(entry) {
        if (!entry) {
            root.ok = false;
            root.error = "no lyrics";
            return;
        }
        root.instrumental = entry.instrumental === true;
        root.plain = entry.plainLyrics || "";
        root.plainLines = root.plain ? root.plain.split("\n").filter(l => l.trim() !== "") : [];
        root.lines = [];
        const sync = entry.syncedLyrics || "";
        if (sync) {
            const re = /\[(\d{1,2}):(\d{2})(?:\.(\d{1,3}))?\]\s*(.*)/;
            for (const line of sync.split("\n")) {
                const m = line.match(re);
                if (!m) continue;
                const ms = m[3] ? Number(m[3].padEnd(3, "0")) / 1000 : 0;
                root.lines.push({ t: Number(m[1]) * 60 + Number(m[2]) + ms, text: m[4].trim() });
            }
            root.lines.sort((a, b) => a.t - b.t);
        }
        root.ok = root.lines.length > 0 || root.plainLines.length > 0 || root.instrumental;
        root.error = root.ok ? "" : "no lyrics";
        root.source = root.instrumental ? "lrclib · instrumental"
            : root.lines.length ? "lrclib · synced"
            : root.plainLines.length ? "lrclib · plain" : "lrclib";
    }

    function _parse(text) {
        root.loading = false;
        try {
            const data = JSON.parse(text);
            if (!Array.isArray(data)) throw new Error("not a list");
            const artist = (Media.artist || "").toLowerCase();
            const title = (Media.title || "").toLowerCase();
            let best = null;
            let bestScore = -1;
            data.forEach(entry => {
                let score = 0;
                if ((entry.artistName || "").toLowerCase() === artist) score += 3;
                else if ((entry.artistName || "").toLowerCase().indexOf(artist) >= 0) score += 1;
                if ((entry.trackName || "").toLowerCase() === title) score += 3;
                else if ((entry.trackName || "").toLowerCase().indexOf(title) >= 0) score += 1;
                if (entry.syncedLyrics) score += 2;
                if (Media.length > 0 && entry.duration) score -= Math.min(2, Math.abs(entry.duration - Media.length) / 5);
                if (score > bestScore) { bestScore = score; best = entry; }
            });
            root._apply(best);
        } catch (e) {
            root._apply(null);
        }
    }

    onActiveChanged: if (root.active || root.dashboardActive) root.refresh()
    onDashboardActiveChanged: if (root.active || root.dashboardActive) root.refresh()

    Connections {
        target: Media
        function onTitleChanged() { if (root.active || root.dashboardActive) root.refresh(); }
        function onArtistChanged() { if (root.active || root.dashboardActive) root.refresh(); }
    }

    Process {
        id: lyricsProc
        command: ["curl", "-s", "--max-time", "15", ""]
        stdout: StdioCollector {
            onStreamFinished: root._parse(this.text)
        }
        onExited: (code, status) => {
            if (code !== 0) {
                root.loading = false;
                root.error = "lyrics unavailable";
            }
        }
    }
}
