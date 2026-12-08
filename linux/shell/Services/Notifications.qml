pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.Notifications

// The notification daemon (org.freedesktop.Notifications). Only one process can own
// that name: while mako runs, this server stays silent.
Singleton {
    id: root

    // Every notification not yet dismissed, newest first.
    readonly property var history: server.trackedNotifications.values.slice().reverse()
    // The ones shown as pop-ups right now, newest first.
    property var popups: []
    property bool doNotDisturb: false
    readonly property int defaultTimeoutMs: 6000
    readonly property int maxPopups: 4

    // How long a pop-up stays; 0 means until dismissed (critical, or the app asked).
    function timeoutMs(n): int {
        if (n.urgency === NotificationUrgency.Critical || n.expireTimeout === 0)
            return 0;
        // The spec says milliseconds; treat tiny values as seconds.
        return n.expireTimeout > 0 ? (n.expireTimeout < 100 ? n.expireTimeout * 1000 : n.expireTimeout) : defaultTimeoutMs;
    }
    // Takes it off screen; it stays in history.
    function hidePopup(n) {
        popups = popups.filter(p => p !== n);
    }
    function dismiss(n) {
        hidePopup(n);
        n.dismiss();
    }
    function clearAll() {
        popups = [];
        for (const n of server.trackedNotifications.values.slice())
            n.dismiss();
    }
    // Runs the default action if the app gave one.
    function activate(n) {
        const a = n.actions.find(a => a.identifier === "default");
        if (a)
            a.invoke();
        dismiss(n);
    }

    NotificationServer {
        id: server
        keepOnReload: false
        actionsSupported: true
        bodyMarkupSupported: true
        bodyHyperlinksSupported: true
        imageSupported: true
        persistenceSupported: true

        onNotification: n => {
            n.tracked = true;
            n.closed.connect(() => root.hidePopup(n));
            if (!root.doNotDisturb || n.urgency === NotificationUrgency.Critical)
                root.popups = [n].concat(root.popups).slice(0, root.maxPopups);
        }
    }
}
