import QtQuick
import Quickshell
import qs.Widgets

Label {
    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    text: Qt.formatDateTime(clock.date, "ddd d MMM   HH:mm")
    font.weight: Font.Medium
}
