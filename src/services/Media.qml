pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.Mpris

// Единственный источник MPRIS для бара и сайдбара.
Item {
    id: root

    property var selected: null
    readonly property var players: Mpris.players.values
    readonly property var player: (root.selected && root.players.indexOf(root.selected) !== -1)
        ? root.selected
        : (root.players.find(p => p.isPlaying) ?? root.players[0] ?? null)
    readonly property bool playing: root.player ? root.player.isPlaying === true : false
    readonly property string title: root.player ? root.player.trackTitle : ""
    readonly property string artist: root.player ? root.player.trackArtist : ""
    readonly property string album: root.player ? root.player.trackAlbum : ""
    readonly property string artUrl: root.player ? root.player.trackArtUrl : ""
    readonly property string identity: root.player ? root.player.identity : ""
    readonly property real length: root.player ? root.player.length : 0
    property real position: 0

    onTitleChanged: root.position = root.player ? root.player.position : 0
    onArtistChanged: root.position = root.player ? root.player.position : 0

    Connections {
        target: root.player
        function onTrackTitleChanged() { root.position = root.player ? root.player.position : 0; }
        function onPlaybackStateChanged() { root.position = root.player ? root.player.position : 0; }
    }

    Timer {
        running: root.playing
        interval: 500
        repeat: true
        onTriggered: root.position = root.player ? root.player.position : 0
    }

    function select(p) { root.selected = p; }

    function toggle() {
        if (root.player && root.player.canTogglePlaying) root.player.togglePlaying();
    }
    function next() {
        if (root.player && root.player.canGoNext) root.player.next();
    }
    function previous() {
        if (root.player && root.player.canGoPrevious) root.player.previous();
    }
    function time(seconds) {
        const s = Math.max(0, Math.floor(seconds || 0));
        return Math.floor(s / 60) + ":" + String(s % 60).padStart(2, "0");
    }
    function progress() {
        return root.length > 0 ? Math.max(0, Math.min(1, root.position / root.length)) : 0;
    }
}
