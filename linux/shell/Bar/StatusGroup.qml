import QtQuick
import QtQuick.Layouts
import qs.Common
import qs.Services
import qs.Widgets

// Network, Bluetooth, volume, notifications and battery, as one button.
// Scroll changes the volume.
Rectangle {
    id: root

    property bool open: false
    signal clicked

    implicitWidth: row.implicitWidth + 2 * Theme.spacing
    implicitHeight: Theme.barHeight - 6
    radius: height / 2
    color: open ? Theme.raised : mouse.containsMouse ? Theme.hover : "transparent"

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
        onWheel: wheel => Audio.setVolume(Audio.volume + (wheel.angleDelta.y > 0 ? 0.05 : -0.05))
    }

    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: 10

        Icon {
            icon: Network.icon
        }

        Icon {
            visible: Bt.available && Bt.enabled
            icon: Bt.icon
        }

        Row {
            spacing: 3
            Icon {
                anchors.verticalCenter: parent.verticalCenter
                icon: Audio.icon
            }
            Label {
                anchors.verticalCenter: parent.verticalCenter
                text: Math.round(Audio.volume * 100) + "%"
                small: true
            }
        }

        Icon {
            visible: Notifications.doNotDisturb || Notifications.history.length > 0
            icon: Notifications.doNotDisturb ? "notifications_off" : "notifications"
            filled: Notifications.history.length > 0
            color: Notifications.history.length > 0 ? Theme.accent : Theme.fg
        }

        Row {
            visible: Power.hasBattery
            spacing: 3
            Icon {
                anchors.verticalCenter: parent.verticalCenter
                icon: Power.icon
                color: Power.low ? Theme.danger : Theme.fg
            }
            Label {
                anchors.verticalCenter: parent.verticalCenter
                text: Math.round(Power.percent) + "%"
                small: true
                color: Power.low ? Theme.danger : Theme.fg
            }
        }
    }
}
