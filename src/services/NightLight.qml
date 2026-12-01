pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Ночной свет через hyprsunset; тёплый фильтр включается/выключается без рестарта.
Item {
    id: root

    property bool enabled: false
    property int temperature: 4000
    property bool daemonRunning: false

    function refreshDaemon() {
        if (!daemon.running) daemon.running = true;
    }

    function apply() {
        if (root.enabled) {
            commandProc.command = ["hyprctl", "hyprsunset", "temperature", String(root.temperature)];
        } else {
            commandProc.command = ["hyprctl", "hyprsunset", "identity"];
        }
        commandProc.running = true;
    }

    function toggle() {
        root.enabled = !root.enabled;
        if (root.enabled && !root.daemonRunning) {
            Quickshell.execDetached(["hyprsunset", "-t", "6000"]);
            startTimer.restart();
        } else {
            root.apply();
        }
    }

    function setTemperature(k) {
        root.temperature = Math.max(1000, Math.min(10000, k));
        if (root.enabled) root.apply();
    }

    Component.onCompleted: root.refreshDaemon()

    Timer {
        id: startTimer
        interval: 450
        onTriggered: root.apply()
    }

    Process {
        id: daemon
        command: ["sh", "-c", "pgrep -x hyprsunset >/dev/null"]
        onExited: (code, status) => root.daemonRunning = code === 0
    }

    Process {
        id: commandProc
        command: ["hyprctl", "hyprsunset", "identity"]
        onExited: (code, status) => {
            if (code === 0) root.refreshDaemon();
        }
    }
}
