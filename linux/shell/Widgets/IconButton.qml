import QtQuick
import qs.Common

// Round icon button. `active` fills it with the accent colour.
Rectangle {
    id: root

    property string icon
    property bool active: false
    property bool danger: false
    property real size: 30
    signal clicked

    implicitWidth: size
    implicitHeight: size
    radius: size / 2
    color: active ? (danger ? Theme.danger : Theme.accent) : mouse.containsMouse ? Theme.hover : "transparent"

    Behavior on color {
        ColorAnimation { duration: Theme.durFast }
    }

    Icon {
        anchors.centerIn: parent
        icon: root.icon
        filled: root.active
        color: root.active ? Theme.onAccent : Theme.fg
        size: Math.round(root.size * 0.6)
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
