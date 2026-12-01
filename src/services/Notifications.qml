pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.Notifications

// Уведомления: сервер, DND, список для сайдбара.
Item {
    id: root

    property bool dnd: false
    property int maxTracked: 24

    readonly property var list: server.trackedNotifications.values
    readonly property int count: root.list.length

    NotificationServer {
        id: server
        actionsSupported: true
        bodySupported: true
        imageSupported: true
        keepOnReload: true
        onNotification: (n) => {
            if (root.dnd) {
                n.tracked = false;
                return;
            }
            n.tracked = true;
            if (server.trackedNotifications.values.length > root.maxTracked) {
                const oldest = server.trackedNotifications.values[0];
                if (oldest) oldest.tracked = false;
            }
        }
    }

    function dismiss(n) {
        if (n) n.tracked = false;
    }

    function clear() {
        root.list.slice().forEach(n => { n.tracked = false; });
    }

    function toggleDnd() { root.dnd = !root.dnd; }
}
