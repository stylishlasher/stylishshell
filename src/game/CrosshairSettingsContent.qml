import QtQuick
import "../theme"
import "../components"
import "."

// Простые настройки в стиле Valorant: одно поле с кодом прицела + центрирование.
FocusScope {
    id: root

    property bool valid: true

    function applyCode(value) {
        const text = String(value || "").trim();
        if (!text || text.indexOf(";") < 0) {
            root.valid = false;
            return;
        }
        const a = text.split(";");
        const p = {};
        for (let i = 0; i + 1 < a.length; i += 2) p[a[i]] = a[i + 1];
        const hex = p.u ? "#" + p.u.slice(0, 6).toLowerCase().padStart(6, "0") : GameStore.crosshairColor;
        const inner = Number(p["0l"] || p["0v"] || 6);
        const outer = Number(p["1l"] || p["1v"] || 2);
        const thickness = Number(p["0t"] || 2);
        const gap = Number(p["0o"] || 3);
        const dot = p.d === "1";
        const size = Math.max(8, Math.min(100, (inner + outer + gap) * 2));
        root.valid = true;
        GameStore.setCrosshair({
            code: text,
            color: /^#[0-9a-fA-F]{6}$/.test(hex) ? hex : GameStore.crosshairColor,
            size: size,
            thickness: Math.max(1, Math.min(8, thickness)),
            gap: Math.max(0, Math.min(40, gap)),
            dot: dot,
            style: p["0a"] === "0" ? "dot" : "cross"
        });
    }

    Column {
        anchors.fill: parent
        anchors.margins: 12
        spacing: 8

        Lb { text: "crosshair"; color: MaterialTheme.primary; px: 9 }
        Lb { text: "Valorant code · one field"; px: 8 }

        Rectangle {
            width: parent.width
            height: 34
            radius: Tokens.radius6
            color: MaterialTheme.surfaceContainerHigh
            border.width: codeField.activeFocus ? 1 : 0
            border.color: MaterialTheme.primary

            TextInput {
                id: codeField
                anchors.fill: parent
                anchors.leftMargin: 8
                anchors.rightMargin: 8
                verticalAlignment: TextInput.AlignVCenter
                text: GameStore.crosshairCode
                selectByMouse: true
                activeFocusOnPress: true
                font.family: Tokens.fontMono
                font.pixelSize: 10
                color: MaterialTheme.surfaceInk
                selectionColor: MaterialTheme.primary
                selectedTextColor: MaterialTheme.surface
                onAccepted: root.applyCode(text)
            }
        }

        Row {
            spacing: 6
            SignalButton {
                label: "apply"
                accent: true
                selected: true
                onClicked: root.applyCode(codeField.text)
            }
            SignalButton {
                label: "center"
                onClicked: {
                    GameStore.setCrosshair({ offsetX: 0, offsetY: 0 });
                    root.valid = true;
                }
            }
        }

        Lb {
            width: parent.width
            text: root.valid ? "paste a code from vcrdb.net" : "invalid code · expected a;b;c;..."
            color: root.valid ? MaterialTheme.surfaceVariantInk : MaterialTheme.error
            px: 8
        }
    }
}
