import QtQuick
import QtQuick.Layouts
import qs.Common

// Quick-settings tile: click toggles, the chevron (if `expandable`) opens details.
Rectangle {
    id: root

    property string icon
    property string title
    property string subtitle
    property bool active: false
    property bool expandable: false
    property bool expanded: false
    signal clicked
    signal expandClicked

    implicitHeight: 52
    radius: Theme.radius
    color: active ? Theme.accent : mouse.containsMouse ? Theme.hover : Theme.raised

    Behavior on color {
        ColorAnimation { duration: Theme.durFast }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: Theme.padding
        anchors.rightMargin: 4
        spacing: Theme.spacing

        Icon {
            icon: root.icon
            filled: root.active
            color: root.active ? Theme.onAccent : Theme.fg
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 0

            Label {
                Layout.fillWidth: true
                text: root.title
                font.weight: Font.Medium
                color: root.active ? Theme.onAccent : Theme.fg
            }

            Label {
                Layout.fillWidth: true
                visible: text !== ""
                text: root.subtitle
                small: true
                color: root.active ? Theme.onAccent : Theme.fgMuted
            }
        }

        IconButton {
            visible: root.expandable
            size: 28
            icon: root.expanded ? "expand_less" : "expand_more"
            onClicked: root.expandClicked()
        }
    }
}
