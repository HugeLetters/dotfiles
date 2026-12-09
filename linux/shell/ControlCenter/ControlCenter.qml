import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import qs.Common
import qs.Services
import qs.Widgets

// Panel in the top-right corner, under the bar: quick tiles, sliders, media,
// notifications, power. A layer-shell surface rather than an xdg popup, so it also opens
// from IPC without a click first. Clicking outside or Esc closes it.
//
// Two surfaces: a transparent full-screen catcher for the click outside, and the panel.
// niri stacks surfaces of one layer in no fixed order, so the panel sits a layer higher
// (Overlay) to stay above the catcher. The panel takes the keyboard exclusively: with
// on-demand focus, a click made niri move keyboard focus, and Qt then cancelled that
// click, so neither the panel nor the catcher ever saw it finish.
Scope {
    id: root

    required property var screen
    readonly property string detail: Panels.detail

    Binding {
        target: Network
        property: "scanning"
        value: root.detail === "wifi"
    }
    Binding {
        target: Bt
        property: "scanning"
        value: root.detail === "bt"
    }

    // Transparent full-screen catcher below the panel; exists only while it's open.
    PanelWindow {
        screen: root.screen
        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.namespace: "hl-shell-dismiss"

        MouseArea {
            anchors.fill: parent
            onClicked: Panels.closeControlCenter()
        }
    }

    PanelWindow {
        screen: root.screen
        anchors {
            top: true
            right: true
        }
        margins {
            top: 4
            right: 6
        }
        implicitWidth: Theme.panelWidth
        implicitHeight: Math.min(body.implicitHeight + 2 * Theme.padding, (root.screen?.height ?? 1000) - Theme.barHeight - 16)
        color: "transparent"
        exclusionMode: ExclusionMode.Normal
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
        WlrLayershell.namespace: "hl-shell-controlcenter"

    Rectangle {
        anchors.fill: parent
        radius: Theme.radiusLarge
        color: Theme.surface
        border.color: Theme.border
        border.width: Theme.borderWidth
        focus: true
        Keys.onEscapePressed: Panels.closeControlCenter()

        Flickable {
            anchors.fill: parent
            anchors.margins: Theme.padding
            contentHeight: body.implicitHeight
            clip: true
            boundsBehavior: Flickable.StopAtBounds

            ColumnLayout {
                id: body
                width: parent.width
                spacing: Theme.padding

                PowerRow {
                    Layout.fillWidth: true
                }

                GridLayout {
                    Layout.fillWidth: true
                    columns: 2
                    rowSpacing: Theme.spacing
                    columnSpacing: Theme.spacing

                    Tile {
                        Layout.fillWidth: true
                        icon: Network.icon
                        title: "Wi-Fi"
                        subtitle: Network.label
                        active: Network.wifiEnabled
                        expandable: true
                        expanded: root.detail === "wifi"
                        onClicked: Network.setWifiEnabled(!Network.wifiEnabled)
                        onExpandClicked: Panels.toggleDetail("wifi")
                    }
                    Tile {
                        Layout.fillWidth: true
                        icon: Bt.icon
                        title: "Bluetooth"
                        subtitle: Bt.label
                        active: Bt.enabled
                        expandable: Bt.available
                        expanded: root.detail === "bt"
                        onClicked: Bt.setEnabled(!Bt.enabled)
                        onExpandClicked: Panels.toggleDetail("bt")
                    }
                    Tile {
                        Layout.fillWidth: true
                        icon: Notifications.doNotDisturb ? "notifications_off" : "notifications"
                        title: "Do not disturb"
                        subtitle: Notifications.doNotDisturb ? "On" : "Off"
                        active: Notifications.doNotDisturb
                        onClicked: Notifications.doNotDisturb = !Notifications.doNotDisturb
                    }
                    PowerProfileTile {
                        Layout.fillWidth: true
                    }
                }

                WifiList {
                    Layout.fillWidth: true
                    visible: root.detail === "wifi"
                }
                BluetoothList {
                    Layout.fillWidth: true
                    visible: root.detail === "bt"
                }

                AudioSliders {
                    Layout.fillWidth: true
                    outputsOpen: root.detail === "audio"
                    onToggleOutputs: Panels.toggleDetail("audio")
                }

                MediaCard {
                    Layout.fillWidth: true
                    visible: Media.player !== null
                }

                NotificationList {
                    Layout.fillWidth: true
                }
            }
        }
    }
}
}
