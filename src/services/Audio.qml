pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.Pipewire

// Громкость/мут default sink через PipeWire.
Item {
    id: root

    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var audio: root.sink ? root.sink.audio : null

    readonly property real volume: root.audio ? root.audio.volume : 0
    readonly property bool muted: root.audio ? root.audio.muted === true : false
    readonly property bool available: root.audio !== null
    readonly property var streams: Pipewire.nodes.values.filter(n => n.isStream && n.audio && !n.isSink)

    PwObjectTracker {
        objects: root.sink ? [root.sink] : []
    }

    PwObjectTracker {
        objects: root.streams
    }

    function streamName(n) {
        if (!n) return "app";
        const p = n.properties || {};
        return p["application.name"] || p["media.name"] || n.nickname || n.description || "app";
    }

    function setStreamVolume(n, v) {
        if (n && n.audio) n.audio.volume = Math.max(0, Math.min(1.5, v));
    }

    function toggleStreamMute(n) {
        if (n && n.audio) n.audio.muted = !n.audio.muted;
    }

    function setVolume(v) {
        if (root.audio) root.audio.volume = Math.max(0, Math.min(1.5, v));
    }

    function changeVolume(delta) {
        root.setVolume(root.volume + delta);
    }

    function toggleMute() {
        if (root.audio) root.audio.muted = !root.audio.muted;
    }
}
