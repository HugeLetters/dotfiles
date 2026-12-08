import QtQuick
import QtQuick.Layouts
import qs.Common

// One row in a details list: icon, text, optional trailing text.
Rectangle {
    id: root

    property string icon
    property string text
    property string trailing
    property bool highlighted: false
    signal clicked

    implicitHeight: 34
    radius: Theme.radiusSmall
    color: mouse.containsMouse ? Theme.hover : "transparent"

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: Theme.spacing
        anchors.rightMargin: Theme.spacing
        spacing: Theme.spacing

        Icon {
            icon: root.icon
            size: Theme.iconSize - 1
            color: root.highlighted ? Theme.accent : Theme.fg
            filled: root.highlighted
        }

        Label {
            Layout.fillWidth: true
            text: root.text
            color: root.highlighted ? Theme.accent : Theme.fg
        }

        Label {
            visible: text !== ""
            text: root.trailing
            small: true
            muted: true
        }
    }
}
