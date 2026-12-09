import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.Common
import qs.Services

// Pop-ups in the top-right corner of the focused screen. Each hides after its
// timeout (paused while the pointer is on it) and stays in the control centre's history.
// They slide in from the right edge and slide out to it; a swipe to the right hides one.
PanelWindow {
    id: root

    // True while there are pop-ups, and for the exit animation after the last one goes.
    property bool lingering: false
    // False until the surface has had time to map, so the first card's enter
    // animation plays on screen instead of during the compositor's round trip.
    property bool ready: false

    screen: Panels.focusedScreen
    // The control centre lists them too, so pop-ups step aside while it's open.
    visible: lingering && Panels.controlCenterOn === ""
    anchors {
        top: true
        right: true
    }
    margins {
        top: 6
        right: 6
    }
    implicitWidth: Theme.panelWidth
    // Tall enough for the cards and their animations; the mask below keeps the empty
    // part from taking clicks, so resizing the surface on every change isn't needed.
    implicitHeight: Math.max(1, (screen?.height ?? 1080) - Theme.barHeight - 12)
    color: "transparent"
    exclusionMode: ExclusionMode.Normal
    exclusiveZone: 0
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "hl-shell-notifications"

    mask: Region {
        item: hitArea
    }

    Item {
        id: hitArea
        width: list.width
        height: list.contentHeight
    }

    Connections {
        target: Notifications
        function onPopupsChanged() {
            if (Notifications.popups.length > 0) {
                linger.stop();
                root.lingering = true;
            } else {
                linger.restart();
            }
        }
    }

    Timer {
        id: linger
        interval: Theme.durSlide + 50
        onTriggered: root.lingering = false
    }

    onVisibleChanged: {
        if (visible)
            mapped.restart();
        else
            ready = false;
    }

    Timer {
        id: mapped
        interval: 60
        onTriggered: root.ready = true
    }

    ListView {
        id: list

        anchors.fill: parent
        spacing: Theme.spacing
        interactive: false
        // A diffing model, so a change adds or removes single rows and the
        // transitions below run only for those.
        model: ScriptModel {
            values: root.ready ? Notifications.popups : []
        }

        delegate: Item {
            id: row
            required property var modelData
            width: list.width
            height: card.height

            // Keeps a dismissed notification's text alive until its card has slid out.
            RetainableLock {
                object: row.modelData
                locked: true
            }

            NotificationCard {
                id: card
                width: row.width
                notification: row.modelData
                swipeable: true
                onSwiped: Notifications.hidePopup(row.modelData)

                Timer {
                    running: interval > 0 && !hover.hovered && !card.leaving
                    interval: row.modelData ? Notifications.timeoutMs(row.modelData) : 0
                    onTriggered: Notifications.hidePopup(row.modelData)
                }
                HoverHandler {
                    id: hover
                }
            }
        }

        add: Transition {
            NumberAnimation {
                property: "opacity"
                from: 0
                to: 1
                duration: Theme.durSlide
                easing.type: Easing.OutCubic
            }
            NumberAnimation {
                property: "x"
                from: list.width / 2
                to: 0
                duration: Theme.durSlide
                easing.type: Easing.OutCubic
            }
        }

        remove: Transition {
            NumberAnimation {
                property: "opacity"
                to: 0
                duration: Theme.durSlide
                easing.type: Easing.InCubic
            }
            NumberAnimation {
                property: "x"
                to: list.width / 2
                duration: Theme.durSlide
                easing.type: Easing.InCubic
            }
        }

        // Cards below a new or gone one move into place; an add cut short ends opaque.
        displaced: Transition {
            NumberAnimation {
                property: "y"
                duration: Theme.durSlide
                easing.type: Easing.OutCubic
            }
            NumberAnimation {
                properties: "opacity"
                to: 1
                duration: Theme.durSlide
            }
            NumberAnimation {
                properties: "x"
                to: 0
                duration: Theme.durSlide
            }
        }
    }
}
