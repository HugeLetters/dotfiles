import QtQuick
import qs.Common

// Horizontal slider. `value` is shown, `moved` reports what the user picked
// (0..to); the owner writes it back, so the slider always shows the real state.
Item {
    id: root

    property real value: 0
    property real to: 1
    property real step: 0.05
    readonly property real fraction: Math.max(0, Math.min(1, value / to))
    signal moved(real value)

    implicitHeight: 20

    function pick(x: real) {
        root.moved(Math.max(0, Math.min(1, x / width)) * to);
    }

    Rectangle {
        id: track
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width
        height: 6
        radius: 3
        color: Theme.hover

        Rectangle {
            width: track.width * root.fraction
            height: parent.height
            radius: parent.radius
            color: Theme.accent
        }
    }

    Rectangle {
        x: root.fraction * (root.width - width)
        anchors.verticalCenter: parent.verticalCenter
        width: 14
        height: 14
        radius: 7
        color: Theme.accent
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onPressed: mouse => root.pick(mouse.x)
        onPositionChanged: mouse => root.pick(mouse.x)
        onWheel: wheel => root.moved(Math.max(0, Math.min(root.to, root.value + (wheel.angleDelta.y > 0 ? root.step : -root.step))))
    }
}
