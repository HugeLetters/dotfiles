pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.UPower

// Battery (UPower), power profile (power-profiles-daemon) and session actions.
// Locking hands over to hypridle/hyprlock through logind; the shell has no lock screen.
Singleton {
    id: root

    readonly property var battery: UPower.displayDevice
    readonly property bool hasBattery: battery?.isLaptopBattery ?? false
    // UPower reports 0..100 or 0..1 depending on version; normalise to 0..100.
    readonly property real percent: {
        const p = battery?.percentage ?? 0;
        return p <= 1 ? p * 100 : p;
    }
    readonly property bool charging: battery?.state === UPowerDeviceState.Charging || battery?.state === UPowerDeviceState.FullyCharged || battery?.state === UPowerDeviceState.PendingCharge
    readonly property bool low: hasBattery && !charging && percent <= 15
    readonly property string icon: charging ? "battery_charging_full" : percent >= 95 ? "battery_full" : "battery_" + Math.min(6, Math.floor(percent / 100 * 7)) + "_bar"
    readonly property string timeLeft: {
        const s = charging ? battery?.timeToFull : battery?.timeToEmpty;
        if (!s || s <= 0)
            return "";
        const h = Math.floor(s / 3600), m = Math.round((s % 3600) / 60);
        return (h > 0 ? h + " h " : "") + m + " min" + (charging ? " to full" : " left");
    }

    readonly property int profile: PowerProfiles.profile
    readonly property bool hasPerformance: PowerProfiles.hasPerformanceProfile
    function setProfile(p: int) {
        PowerProfiles.profile = p;
    }

    function lock() {
        Quickshell.execDetached(["loginctl", "lock-session"]);
    }
    function suspend() {
        Quickshell.execDetached(["systemctl", "suspend"]);
    }
    function logout() {
        Quickshell.execDetached(["niri", "msg", "action", "quit", "--skip-confirmation"]);
    }
    function reboot() {
        Quickshell.execDetached(["systemctl", "reboot"]);
    }
    function powerOff() {
        Quickshell.execDetached(["systemctl", "poweroff"]);
    }
}
