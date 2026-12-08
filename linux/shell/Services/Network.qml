pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Networking

// NetworkManager through Quickshell.Networking: Wi-Fi state, scan list, wired link.
Singleton {
    id: root

    readonly property var devices: Networking.devices.values
    readonly property var wifiDevice: devices.find(d => d.type === DeviceType.Wifi) ?? null
    readonly property bool wiredConnected: devices.some(d => d.type === DeviceType.Wired && d.connected)
    readonly property bool wifiEnabled: Networking.wifiEnabled
    readonly property var wifiNetworks: wifiDevice ? wifiDevice.networks.values.slice().sort((a, b) => (b.connected - a.connected) || (b.signalStrength - a.signalStrength)) : []
    readonly property var activeWifi: wifiNetworks.find(n => n.connected) ?? null

    // Set while a list is on screen; scanning costs power.
    property bool scanning: false

    readonly property string icon: wiredConnected ? "lan" : !wifiEnabled ? "wifi_off" : activeWifi ? strengthIcon(activeWifi.signalStrength) : "signal_wifi_0_bar"
    readonly property string label: wiredConnected ? "Wired" : !wifiEnabled ? "Wi-Fi off" : activeWifi ? activeWifi.name : "Not connected"

    function strengthIcon(s: real): string {
        return s < 0.3 ? "network_wifi_1_bar" : s < 0.55 ? "network_wifi_2_bar" : s < 0.8 ? "network_wifi_3_bar" : "signal_wifi_4_bar";
    }
    function setWifiEnabled(on: bool) {
        Networking.wifiEnabled = on;
    }
    function isSecure(net): bool {
        return net.security !== WifiSecurityType.Open && net.security !== WifiSecurityType.Unknown;
    }
    // A password is needed only for a secured network NetworkManager doesn't know yet.
    function needsPassword(net): bool {
        return !net.known && isSecure(net);
    }
    function connectTo(net, password: string) {
        if (password)
            net.connectWithPsk(password);
        else
            net.connect();
    }

    Binding {
        when: root.wifiDevice !== null
        target: root.wifiDevice
        property: "scannerEnabled"
        value: root.scanning && root.wifiEnabled
    }
}
