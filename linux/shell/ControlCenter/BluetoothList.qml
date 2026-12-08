import QtQuick
import QtQuick.Layouts
import qs.Common
import qs.Services
import qs.Widgets

// Paired and nearby devices. Click connects, disconnects or pairs.
ColumnLayout {
    spacing: 2

    Label {
        visible: !Bt.enabled || Bt.devices.length === 0
        text: Bt.enabled ? "Looking for devices…" : "Bluetooth is off"
        muted: true
        small: true
    }

    Repeater {
        model: Bt.enabled ? Bt.devices.slice(0, 10) : []

        delegate: ListRow {
            required property var modelData
            Layout.fillWidth: true
            icon: modelData.connected ? "bluetooth_connected" : "bluetooth"
            text: modelData.name || modelData.address
            highlighted: modelData.connected
            trailing: modelData.pairing ? "Pairing…" : modelData.connected ? (modelData.batteryAvailable ? Math.round(modelData.battery * 100) + "%" : "Connected") : modelData.paired ? "Paired" : ""
            onClicked: Bt.activate(modelData)
        }
    }
}
