import QtQuick
import qs.Common

Rectangle {
    id: root

    property string text
    property bool danger: false
    signal clicked

    implicitWidth: label.implicitWidth + 2 * Theme.padding
    implicitHeight: 28
    radius: Theme.radiusSmall
    color: danger ? Theme.danger : mouse.containsMouse ? Theme.hover : Theme.raised

    Label {
        id: label
        anchors.centerIn: parent
        text: root.text
        small: true
        color: root.danger ? Theme.onAccent : Theme.fg
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
