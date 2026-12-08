//@ pragma UseQApplication
//@ pragma IconTheme Yaru
//@ pragma Env QT_QUICK_CONTROLS_STYLE=Basic
//@ pragma Env QSG_RENDER_LOOP=threaded

// HugeLetters' shell for niri: bar, notifications, control centre.
// Started from DankMaterialShell v2.1.2 (MIT); see CREDITS.md and README.md.

import QtQuick
import Quickshell
import qs.Bar
import qs.Notifications

ShellRoot {
    Variants {
        model: Quickshell.screens

        Bar {
            required property var modelData
            screen: modelData
        }
    }

    NotificationPopups {}

    Ipc {}
}
