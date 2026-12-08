import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import qs.Common
import qs.Services
import qs.Widgets

// One notification: icon or image, app, summary, body, actions, close button.
// Click runs the default action. `flat` is the history look inside the control centre.
Rectangle {
    id: root

    required property var notification
    property bool flat: false
    readonly property string imageSource: {
        const n = notification;
        if (!n)
            return "";
        if (n.image)
            return n.image;
        if (n.appIcon.startsWith("/") || n.appIcon.startsWith("file:"))
            return n.appIcon;
        return n.appIcon && Quickshell.hasThemeIcon(n.appIcon) ? Quickshell.iconPath(n.appIcon) : "";
    }

    implicitHeight: content.implicitHeight + 2 * Theme.padding
    radius: Theme.radius
    color: flat ? Theme.raised : Theme.surface
    border.color: notification?.urgency === 2 ? Theme.danger : flat ? "transparent" : Theme.border
    border.width: Theme.borderWidth

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: Notifications.activate(root.notification)
    }

    RowLayout {
        id: content
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: Theme.padding
        spacing: Theme.padding

        IconImage {
            Layout.alignment: Qt.AlignTop
            visible: root.imageSource !== "" && status === Image.Ready
            implicitSize: 36
            source: root.imageSource
            asynchronous: true
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2

            RowLayout {
                Layout.fillWidth: true
                Label {
                    Layout.fillWidth: true
                    text: root.notification?.appName ?? ""
                    small: true
                    muted: true
                }
                IconButton {
                    icon: "close"
                    size: 22
                    onClicked: Notifications.dismiss(root.notification)
                }
            }
            Label {
                Layout.fillWidth: true
                text: root.notification?.summary ?? ""
                font.weight: Font.Medium
                wrapMode: Text.Wrap
                maximumLineCount: 2
            }
            Label {
                Layout.fillWidth: true
                visible: text !== ""
                text: root.notification?.body ?? ""
                textFormat: Text.StyledText
                wrapMode: Text.Wrap
                maximumLineCount: root.flat ? 2 : 5
                muted: true
                onLinkActivated: link => Qt.openUrlExternally(link)
            }
            Flow {
                Layout.fillWidth: true
                Layout.topMargin: 4
                spacing: 6
                visible: actions.count > 0

                Repeater {
                    id: actions
                    model: (root.notification?.actions ?? []).filter(a => a.identifier !== "default")
                    delegate: TextButton {
                        required property var modelData
                        text: modelData.text
                        onClicked: {
                            modelData.invoke();
                            Notifications.dismiss(root.notification);
                        }
                    }
                }
            }
        }
    }
}
