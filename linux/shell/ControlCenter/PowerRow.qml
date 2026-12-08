import QtQuick
import QtQuick.Layouts
import qs.Common
import qs.Services
import qs.Widgets

// Battery summary and session buttons. Log out, restart and power off ask for a second click.
RowLayout {
    id: root

    property string armed: ""

    function run(name, action) {
        if (armed === name) {
            armed = "";
            action();
        } else {
            armed = name;
            disarm.restart();
        }
    }

    spacing: 4

    Timer {
        id: disarm
        interval: 3000
        onTriggered: root.armed = ""
    }

    Icon {
        visible: Power.hasBattery
        icon: Power.icon
        color: Power.low ? Theme.danger : Theme.fg
    }
    Label {
        Layout.fillWidth: true
        text: root.armed !== "" ? "Click again to confirm" : Power.hasBattery ? Math.round(Power.percent) + "%" + (Power.timeLeft ? "  ·  " + Power.timeLeft : "") : ""
        color: root.armed !== "" ? Theme.danger : Theme.fg
    }

    IconButton {
        icon: "lock"
        onClicked: Power.lock()
    }
    IconButton {
        icon: "bedtime"
        onClicked: Power.suspend()
    }
    IconButton {
        icon: "logout"
        active: root.armed === "logout"
        danger: true
        onClicked: root.run("logout", Power.logout)
    }
    IconButton {
        icon: "restart_alt"
        active: root.armed === "reboot"
        danger: true
        onClicked: root.run("reboot", Power.reboot)
    }
    IconButton {
        icon: "power_settings_new"
        active: root.armed === "off"
        danger: true
        onClicked: root.run("off", Power.powerOff)
    }
}
