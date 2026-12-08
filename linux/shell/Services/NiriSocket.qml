pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Io

// A niri IPC socket that redials with backoff. From DankMaterialShell's DSocket (MIT):
// Quickshell's Socket can't redial after a failed attempt, so every attempt gets a fresh one.
Item {
    id: root

    property string path
    property var parser: null
    property bool linkUp: false
    property int _attempt: 0
    signal linked

    function send(data) {
        const socket = loader.item;
        if (!socket || !linkUp)
            return;
        socket.write((typeof data === "string" ? data : JSON.stringify(data)) + "\n");
        socket.flush();
    }

    function _redial() {
        loader.active = false;
        linkUp = false;
        if (path !== "")
            loader.active = true;
    }

    function _retryLater() {
        retry.interval = Math.min(400 * Math.pow(2, Math.min(_attempt, 6)), 15000);
        retry.restart();
        _attempt++;
    }

    Component.onCompleted: _redial()

    Loader {
        id: loader
        active: false
        onLoaded: item.connected = true

        sourceComponent: Socket {
            path: root.path
            parser: root.parser

            onConnectionStateChanged: {
                root.linkUp = connected;
                if (connected) {
                    root._attempt = 0;
                    root.linked();
                } else {
                    root._retryLater();
                }
            }
            onError: if (!root.linkUp) root._retryLater()
        }
    }

    Timer {
        id: retry
        onTriggered: root._redial()
    }
}
