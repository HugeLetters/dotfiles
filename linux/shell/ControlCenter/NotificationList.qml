import QtQuick
import QtQuick.Layouts
import qs.Common
import qs.Notifications
import qs.Services
import qs.Widgets

// Notification history with "clear all".
ColumnLayout {
    spacing: Theme.spacing

    RowLayout {
        Layout.fillWidth: true
        Label {
            Layout.fillWidth: true
            text: Notifications.history.length > 0 ? "Notifications" : "No notifications"
            muted: Notifications.history.length === 0
            font.weight: Font.Medium
        }
        IconButton {
            visible: Notifications.history.length > 0
            icon: "delete_sweep"
            size: 26
            onClicked: Notifications.clearAll()
        }
    }

    Repeater {
        model: Notifications.history.slice(0, 20)
        delegate: NotificationCard {
            required property var modelData
            Layout.fillWidth: true
            notification: modelData
            flat: true
        }
    }
}
