import QtQuick
import qs.Common
import qs.Services

// niri workspaces on this output: a pill for the active one, dots for the rest
// (dim when empty). Click to focus. If niri has no output by this screen's name
// (the shell runs under another compositor for testing), it shows niri's focused output.
Row {
    id: root

    property string output
    readonly property string niriOutput: Niri.workspaces.some(w => w.output === output) ? output : Niri.focusedOutput

    spacing: 6

    Repeater {
        model: Niri.workspacesOn(root.niriOutput)

        delegate: Rectangle {
            required property var modelData
            readonly property bool empty: modelData.active_window_id === null || modelData.active_window_id === undefined

            anchors.verticalCenter: parent.verticalCenter
            width: modelData.is_active ? 22 : 8
            height: 8
            radius: 4
            color: modelData.is_urgent ? Theme.danger : modelData.is_active ? Theme.accent : empty ? Theme.border : Theme.fgMuted

            Behavior on width {
                NumberAnimation { duration: Theme.durNormal; easing.type: Easing.OutCubic }
            }

            MouseArea {
                anchors.fill: parent
                anchors.margins: -4
                cursorShape: Qt.PointingHandCursor
                onClicked: Niri.focusWorkspace(parent.modelData.id)
            }
        }
    }
}
