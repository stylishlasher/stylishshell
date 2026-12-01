pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pam

// Блокировка сессии: состояние + PAM-аутентификация.
// Общее для всех экранов, чтобы ввод пароля жил в одном месте.
Item {
    id: root

    property bool locked: false
    property string password: ""
    property bool busy: false
    property bool failed: false
    property string pamError: ""
    property int attempts: 0

    readonly property string userName: Quickshell.env("USER") || "user"

    function lock() {
        root.password = "";
        root.failed = false;
        root.busy = false;
        root.pamError = "";
        root.attempts = 0;
        root.locked = true;
    }

    function unlock() {
        if (pam.active) pam.abort();
        root.locked = false;
        root.password = "";
        root.failed = false;
        root.busy = false;
        root.pamError = "";
        root.attempts = 0;
    }

    function tryUnlock() {
        if (root.busy || root.password.length === 0) return;
        root.busy = true;
        root.failed = false;
        root.pamError = "";
        if (!pam.start()) {
            root.busy = false;
            root.failed = true;
            root.pamError = "PAM не запустился";
        }
    }

    function failOpen(reason) {
        // Страховка: если PAM сломан, не запираемся насмерть.
        root.pamError = reason;
        root.locked = false;
        root.password = "";
        root.busy = false;
    }

    PamContext {
        id: pam

        onPamMessage: {
            if (root.busy && pam.responseRequired) pam.respond(root.password);
        }

        onError: (error) => {
            root.failOpen("PAM error: " + error);
        }

        onCompleted: (result) => {
            if (result === PamResult.Success) {
                root.unlock();
                return;
            }
            root.busy = false;
            root.password = "";
            if (result === PamResult.Error) {
                root.failOpen("PAM недоступен — сессия разблокирована");
                return;
            }
            root.attempts += 1;
            root.failed = true;
        }
    }
}
