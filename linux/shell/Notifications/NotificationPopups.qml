import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.Common
import qs.Services

// Pop-ups in the top-right corner of the focused screen. Each hides after its
// timeout (paused while the pointer is on it) and stays in the control centre's history.
PanelWindow {
    id: root

    screen: Panels.focusedScreen
    // The control centre lists them too, so pop-ups step aside while it's open.
    visible: Notifications.popups.length > 0 && Panels.controlCenterOn === ""
    anchors {
        top: true
        right: true
    }
    margins {
        top: 6
        right: 6
    }
    implicitWidth: Theme.panelWidth
    implicitHeight: Math.max(1, column.implicitHeight)
    color: "transparent"
    exclusionMode: ExclusionMode.Normal
    exclusiveZone: 0
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "hl-shell-notifications"

    Column {
        id: column
        width: parent.width
        spacing: Theme.spacing

        Repeater {
            model: Notifications.popups

            delegate: NotificationCard {
                id: card
                required property var modelData
                width: column.width
                notification: modelData

                Timer {
                    running: Notifications.timeoutMs(card.modelData) > 0 && !hover.hovered
                    interval: Notifications.timeoutMs(card.modelData)
                    onTriggered: Notifications.hidePopup(card.modelData)
                }
                HoverHandler {
                    id: hover
                }
            }
        }
    }
}
