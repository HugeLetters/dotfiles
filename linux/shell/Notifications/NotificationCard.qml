import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import qs.Common
import qs.Services
import qs.Widgets

// One notification: icon or image, app, summary, body, actions, close button.
// Click runs the default action. `flat` is the history look inside the control centre.
// With `swipeable`, a drag to the right past a third of the width slides it off and
// emits `swiped`; a shorter drag springs back.
Rectangle {
    id: root

    required property var notification
    property bool flat: false
    property bool swipeable: false
    signal swiped

    // How far the card is dragged to the right, in pixels.
    property real offset: 0
    property bool leaving: false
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
    opacity: 1 - 0.7 * Math.min(1, offset / Math.max(1, width))
    transform: Translate {
        x: root.offset
    }

    NumberAnimation {
        id: settle
        target: root
        property: "offset"
        duration: Theme.durSlide
        easing.type: Easing.OutCubic
        onFinished: {
            if (root.leaving)
                root.swiped();
        }
    }

    MouseArea {
        id: mouse

        // Pointer x where the press started, in the card's unmoved coordinates.
        property real startX: 0
        property real startOffset: 0
        property bool swiping: false

        anchors.fill: parent
        cursorShape: swiping ? Qt.ClosedHandCursor : Qt.PointingHandCursor
        preventStealing: true
        onPressed: m => {
            settle.stop();
            swiping = false;
            startOffset = root.offset;
            startX = m.x + root.offset;
        }
        onPositionChanged: m => {
            if (!root.swipeable || root.leaving)
                return;
            const dx = m.x + root.offset - startX;
            if (!swiping && Math.abs(dx) > 8)
                swiping = true;
            if (swiping)
                root.offset = Math.max(0, startOffset + dx);
        }
        onReleased: {
            if (!swiping)
                return;
            root.leaving = root.offset > root.width / 3;
            settle.to = root.leaving ? root.width + 2 * Theme.padding : 0;
            settle.start();
        }
        onCanceled: {
            if (!root.leaving) {
                settle.to = 0;
                settle.start();
            }
        }
        onClicked: {
            if (!swiping && !root.leaving)
                Notifications.activate(root.notification);
        }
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
