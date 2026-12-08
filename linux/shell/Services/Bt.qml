pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Bluetooth

// BlueZ through Quickshell.Bluetooth: the default adapter and its devices.
Singleton {
    id: root

    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property bool available: adapter !== null
    readonly property bool enabled: adapter?.enabled ?? false
    // Connected first, then paired, then the rest that have a name.
    readonly property var devices: (adapter?.devices.values ?? []).filter(d => d.connected || d.paired || d.deviceName).slice().sort((a, b) => (b.connected - a.connected) || (b.paired - a.paired) || a.name.localeCompare(b.name))
    readonly property var connected: devices.filter(d => d.connected)

    // Set while a list is on screen.
    property bool scanning: false

    readonly property string icon: !enabled ? "bluetooth_disabled" : connected.length > 0 ? "bluetooth_connected" : "bluetooth"
    readonly property string label: !available ? "No adapter" : !enabled ? "Off" : connected.length === 1 ? connected[0].name : connected.length > 1 ? connected.length + " devices" : "On"

    function setEnabled(on: bool) {
        if (adapter)
            adapter.enabled = on;
    }
    // Connects a paired device, pairs an unpaired one, disconnects a connected one.
    function activate(device) {
        if (device.connected)
            device.disconnect();
        else if (device.paired)
            device.connect();
        else
            device.pair();
    }

    Binding {
        when: root.adapter !== null
        target: root.adapter
        property: "discovering"
        value: root.scanning && root.enabled
    }
}
