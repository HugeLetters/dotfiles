import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import qs.Common
import qs.ControlCenter

// The top bar for one screen. The status group on the right opens the control centre.
PanelWindow {
    id: bar

    anchors {
        top: true
        left: true
        right: true
    }
    implicitHeight: Theme.barHeight
    color: Theme.bar
    WlrLayershell.namespace: "hl-shell-bar"

    Workspaces {
        anchors.left: parent.left
        anchors.leftMargin: Theme.padding
        anchors.verticalCenter: parent.verticalCenter
        output: bar.screen?.name ?? ""
    }

    Clock {
        anchors.centerIn: parent
    }

    RowLayout {
        anchors.right: parent.right
        anchors.rightMargin: Theme.spacing
        anchors.verticalCenter: parent.verticalCenter
        spacing: Theme.spacing

        Tray {
            window: bar
        }

        StatusGroup {
            id: status
            open: Panels.controlCenterOn === (bar.screen?.name ?? "")
            onClicked: Panels.toggleControlCenter(bar.screen?.name ?? "")
        }
    }

    LazyLoader {
        active: status.open
        ControlCenter {
            screen: bar.screen
        }
    }
}
