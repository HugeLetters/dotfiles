pragma Singleton

import Quickshell
import qs.Services

// Which screen the shell's pop-ups go to, and what the control centre shows.
Singleton {
    // Name of the screen whose control centre is open; "" when none.
    property string controlCenterOn: ""
    // The open detail list in the control centre: "", "wifi", "bt" or "audio".
    property string detail: ""
    // The screen niri has focused, or the first one if niri's output isn't a screen here.
    readonly property var focusedScreen: Quickshell.screens.find(s => s.name === Niri.focusedOutput) ?? Quickshell.screens[0] ?? null

    function toggleControlCenter(screenName: string) {
        controlCenterOn = controlCenterOn === screenName ? "" : screenName;
        detail = "";
    }

    function closeControlCenter() {
        controlCenterOn = "";
        detail = "";
    }

    function toggleDetail(name: string) {
        detail = detail === name ? "" : name;
    }
}
