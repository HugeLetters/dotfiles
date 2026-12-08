import QtQuick
import QtQuick.Layouts
import qs.Common
import qs.Services
import qs.Widgets

// Networks in range. Click connects (asks for a password if NetworkManager has none)
// or disconnects the current one.
ColumnLayout {
    id: root

    property var asking: null

    spacing: 2

    Label {
        visible: !Network.wifiEnabled || Network.wifiNetworks.length === 0
        text: Network.wifiEnabled ? "Scanning…" : "Wi-Fi is off"
        muted: true
        small: true
    }

    Repeater {
        model: Network.wifiNetworks.slice(0, 10)

        delegate: ColumnLayout {
            id: entry
            required property var modelData
            Layout.fillWidth: true
            spacing: 2

            ListRow {
                Layout.fillWidth: true
                icon: Network.strengthIcon(entry.modelData.signalStrength)
                text: entry.modelData.name
                highlighted: entry.modelData.connected
                trailing: entry.modelData.stateChanging ? "…" : entry.modelData.connected ? "Connected" : Network.isSecure(entry.modelData) ? "Secured" : ""
                onClicked: {
                    const net = entry.modelData;
                    if (net.connected)
                        net.disconnect();
                    else if (Network.needsPassword(net))
                        root.asking = root.asking === net ? null : net;
                    else
                        Network.connectTo(net, "");
                }
            }

            Rectangle {
                Layout.fillWidth: true
                visible: root.asking === entry.modelData
                implicitHeight: 32
                radius: Theme.radiusSmall
                color: Theme.raised
                border.color: Theme.accent
                border.width: Theme.borderWidth

                TextInput {
                    id: password
                    anchors.fill: parent
                    anchors.leftMargin: Theme.spacing
                    anchors.rightMargin: Theme.spacing
                    verticalAlignment: TextInput.AlignVCenter
                    echoMode: TextInput.Password
                    color: Theme.fg
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSize
                    focus: parent.visible
                    onAccepted: {
                        Network.connectTo(entry.modelData, text);
                        text = "";
                        root.asking = null;
                    }
                    Keys.onEscapePressed: root.asking = null

                    Label {
                        visible: password.text === ""
                        anchors.verticalCenter: parent.verticalCenter
                        text: "Password, then Enter"
                        muted: true
                    }
                }
            }
        }
    }
}
