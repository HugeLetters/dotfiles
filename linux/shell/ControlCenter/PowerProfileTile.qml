import QtQuick
import Quickshell.Services.UPower
import qs.Services
import qs.Widgets

// Cycles power saver -> balanced -> performance (if the machine has it).
Tile {
    readonly property var order: Power.hasPerformance ? [PowerProfile.PowerSaver, PowerProfile.Balanced, PowerProfile.Performance] : [PowerProfile.PowerSaver, PowerProfile.Balanced]

    icon: Power.profile === PowerProfile.PowerSaver ? "eco" : Power.profile === PowerProfile.Performance ? "speed" : "balance"
    title: "Power"
    subtitle: Power.profile === PowerProfile.PowerSaver ? "Power saver" : Power.profile === PowerProfile.Performance ? "Performance" : "Balanced"
    active: Power.profile !== PowerProfile.Balanced
    onClicked: Power.setProfile(order[(order.indexOf(Power.profile) + 1) % order.length])
}
