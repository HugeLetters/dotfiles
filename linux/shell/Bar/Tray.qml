import QtQuick
import Quickshell
import Quickshell.Services.SystemTray
import Quickshell.Widgets
import qs.Common

// StatusNotifier tray. Left click activates, right click opens the app's menu.
Row {
    id: root

    required property var window

    spacing: 6

    Repeater {
        model: SystemTray.items

        delegate: MouseArea {
            id: item
            required property SystemTrayItem modelData

            // Passive items stay hidden (SNI spec); reacts to status changes.
            visible: modelData.status !== Status.Passive
            width: 18
            height: 18
            acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
            cursorShape: Qt.PointingHandCursor

            onClicked: mouse => {
                if (mouse.button === Qt.MiddleButton) {
                    modelData.secondaryActivate();
                } else if (mouse.button === Qt.RightButton || modelData.onlyMenu) {
                    if (modelData.hasMenu) {
                        const p = item.mapToItem(root.window.contentItem, 0, item.height + 6);
                        modelData.display(root.window, p.x, p.y);
                    }
                } else {
                    modelData.activate();
                }
            }
            onWheel: wheel => modelData.scroll(wheel.angleDelta.y / 120, false)

            IconImage {
                anchors.fill: parent
                source: item.modelData.icon
                asynchronous: true
            }
        }
    }
}
