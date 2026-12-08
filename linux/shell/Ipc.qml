import QtQuick
import Quickshell
import Quickshell.Io
import qs.Common
import qs.Services

// Commands for `qs -p <dir> ipc call <target> <function> [args]`.
Scope {
    IpcHandler {
        target: "theme"

        function set(name: string): string {
            return Theme.set(name) ? "ok" : "unknown theme: " + name + " (have: " + Theme.names.join(", ") + ")";
        }
        function get(): string {
            return Theme.name;
        }
        function list(): string {
            return Theme.names.join("\n");
        }
    }

    IpcHandler {
        target: "controlcenter"

        function toggle(): void {
            Panels.toggleControlCenter(Panels.focusedScreen?.name ?? "");
        }
        function close(): void {
            Panels.closeControlCenter();
        }
        // Opens it with a detail list: wifi, bt or audio.
        function openDetail(detail: string): void {
            const name = Panels.focusedScreen?.name ?? "";
            if (Panels.controlCenterOn !== name)
                Panels.toggleControlCenter(name);
            Panels.detail = detail;
        }
    }

    IpcHandler {
        target: "notifications"

        function toggleDnd(): string {
            Notifications.doNotDisturb = !Notifications.doNotDisturb;
            return Notifications.doNotDisturb ? "on" : "off";
        }
        function clear(): void {
            Notifications.clearAll();
        }
    }
}
