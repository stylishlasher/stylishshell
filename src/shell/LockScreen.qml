import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import "../services"
import "../theme"
import "../lock"

// Сессионная блокировка (ext-session-lock). Одна на весь shell:
// WlSessionLock сам создаёт поверхность на каждый экран.
Scope {
    id: root

    WlSessionLock {
        id: sessionLock
        locked: Lock.locked

        WlSessionLockSurface {
            color: MaterialTheme.surface
            LockSurface { anchors.fill: parent }
        }
    }

    IpcHandler {
        target: "lock"

        function lock(): void { Lock.lock(); }
        function unlock(): void { Lock.unlock(); }
        function toggle(): void { if (Lock.locked) Lock.unlock(); else Lock.lock(); }
    }
}
