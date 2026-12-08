pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// niri workspaces from its event stream ($NIRI_SOCKET). Event handling is cut down
// from DankMaterialShell's NiriService (MIT).
Singleton {
    id: root

    readonly property bool available: socketPath !== ""
    // niri workspace objects: { id, idx, name, output, is_active, is_focused, is_urgent, active_window_id }
    property var workspaces: []
    readonly property string focusedOutput: (workspaces.find(w => w.is_focused) ?? {}).output ?? ""

    readonly property string socketPath: Quickshell.env("NIRI_SOCKET") ?? ""

    // Workspaces on one output, in niri's order.
    function workspacesOn(output: string): var {
        return workspaces.filter(w => w.output === output);
    }

    function focusWorkspace(id: int) {
        requests.send({ "Action": { "FocusWorkspace": { "reference": { "Id": id } } } });
    }

    function _setWorkspaces(list) {
        workspaces = list.slice().sort((a, b) => (a.output ?? "").localeCompare(b.output ?? "") || a.idx - b.idx);
    }

    function _handle(event) {
        if (event.WorkspacesChanged) {
            _setWorkspaces(event.WorkspacesChanged.workspaces);
        } else if (event.WorkspaceActivated) {
            const e = event.WorkspaceActivated;
            const target = workspaces.find(w => w.id === e.id);
            if (!target)
                return;
            _setWorkspaces(workspaces.map(w => {
                const c = Object.assign({}, w);
                if (w.output === target.output)
                    c.is_active = w.id === e.id;
                if (e.focused)
                    c.is_focused = w.id === e.id;
                return c;
            }));
        } else if (event.WorkspaceActiveWindowChanged) {
            const e = event.WorkspaceActiveWindowChanged;
            _setWorkspaces(workspaces.map(w => w.id === e.workspace_id ? Object.assign({}, w, { "active_window_id": e.active_window_id }) : w));
        } else if (event.WorkspaceUrgencyChanged) {
            const e = event.WorkspaceUrgencyChanged;
            _setWorkspaces(workspaces.map(w => w.id === e.id ? Object.assign({}, w, { "is_urgent": e.urgent }) : w));
        }
    }

    NiriSocket {
        path: root.socketPath
        onLinked: send('"EventStream"')
        parser: SplitParser {
            onRead: line => {
                try {
                    root._handle(JSON.parse(line));
                } catch (e) {
                    console.warn("niri: bad event", line, e);
                }
            }
        }
    }

    NiriSocket {
        id: requests
        path: root.socketPath
        parser: SplitParser {
            onRead: _ => {}
        }
    }
}
