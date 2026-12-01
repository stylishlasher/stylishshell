pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Networking
import Quickshell.Bluetooth

// Wi-Fi и Bluetooth: состояние и переключатели.
Item {
    id: root

    readonly property var wifiDevice: {
        const list = Networking.devices.values;
        return list.find(d => d.type === DeviceType.Wifi && d.connected)
            ?? list.find(d => d.type === DeviceType.Wifi)
            ?? null;
    }

    readonly property var wifiNetworks: root.wifiDevice ? root.wifiDevice.networks.values : []
    readonly property var wifiConnected: root.wifiNetworks.find(n => n.connected) ?? null
    readonly property string wifiName: root.wifiConnected ? root.wifiConnected.name : ""
    readonly property bool wifiEnabled: Networking.wifiEnabled === true
    readonly property bool wifiOn: root.wifiEnabled && root.wifiConnected !== null

    readonly property var btAdapter: Bluetooth.defaultAdapter
    readonly property bool bluetoothEnabled: root.btAdapter ? root.btAdapter.enabled === true : false
    readonly property var btDevices: Bluetooth.devices.values
    readonly property var btConnected: root.btDevices.find(d => d.connected) ?? null
    readonly property bool bluetoothOn: root.bluetoothEnabled && root.btConnected !== null

    readonly property var wifiList: {
        const seen = ({});
        root.wifiNetworks.forEach(n => {
            if (!n || !n.name) return;
            const prev = seen[n.name];
            if (!prev || (n.signalStrength || 0) > (prev.signalStrength || 0)) seen[n.name] = n;
        });
        return Object.keys(seen).map(k => seen[k]).sort((a, b) => {
            if (a.connected !== b.connected) return a.connected ? -1 : 1;
            if (a.known !== b.known) return a.known ? -1 : 1;
            return (b.signalStrength || 0) - (a.signalStrength || 0);
        });
    }

    readonly property var btList: {
        return root.btDevices.filter(d => d && (d.paired || d.connected || d.name))
            .sort((a, b) => (b.connected - a.connected) || (b.paired - a.paired) || String(a.name).localeCompare(String(b.name)));
    }

    function toggleWifi() { Networking.wifiEnabled = !root.wifiEnabled; }
    function setWifi(on) { Networking.wifiEnabled = on; }
    function scan() {
        if (!root.wifiDevice) return;
        root.wifiDevice.scannerEnabled = true;
        scanTimer.restart();
    }
    function isSecured(network) {
        if (!network) return false;
        return network.security !== WifiSecurityType.Open && network.security !== WifiSecurityType.Owe;
    }
    function connect(network, psk) {
        if (!network) return;
        if (psk && root.isSecured(network)) network.connectWithPsk(psk);
        else network.connect();
    }
    function disconnect(network) {
        if (network) network.disconnect();
    }
    function toggleBt() {
        if (root.btAdapter) root.btAdapter.enabled = !root.bluetoothEnabled;
    }

    Timer {
        id: scanTimer
        interval: 12000
        onTriggered: if (root.wifiDevice) root.wifiDevice.scannerEnabled = false
    }
    function toggleBluetooth() {
        if (root.btAdapter) root.btAdapter.enabled = !root.bluetoothEnabled;
    }
}
