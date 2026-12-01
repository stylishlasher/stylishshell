import QtQuick
import Quickshell
import Quickshell.Wayland
import "../theme"
import "../services"
import "../compositor"

// Новогодний снег: Canvas на Bottom-слое, только на пустом рабочем столе.
PanelWindow {
    id: root

    required property var screenData
    property var layout: null

    screen: root.screenData
    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }
    color: "transparent"
    visible: Festive.enabled && Festive.snow && !Motion.reduce && !Compositor.hasFullscreen
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Background
    WlrLayershell.namespace: "stylishshell-snow"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    mask: Region {}

    Canvas {
        id: snow
        anchors.fill: parent
        antialiasing: true
        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()

        Connections {
            target: Festive
            function onTimeChanged() { snow.requestPaint(); }
        }

        onPaint: {
            const ctx = getContext("2d");
            ctx.reset();
            if (!Festive.enabled || !Festive.snow) return;
            const n = Math.max(28, Math.min(64, Math.round(width / 30)));
            for (let i = 0; i < n; i++) {
                const seed = (i * 37 + 11) % 97;
                const lane = ((seed * 13) % 100) / 100;
                const speed = 16 + (i % 6) * 7;
                const y = ((Festive.time * speed + i * 61) % (height + 60)) - 30;
                const sway = Math.sin(Festive.time * (0.45 + (i % 4) * 0.08) + i) * (8 + i % 7);
                const x = lane * width + sway;
                const size = 0.8 + (i % 5) * 0.55;
                ctx.globalAlpha = 0.25 + (i % 4) * 0.18;
                ctx.fillStyle = i % 3 === 0 ? Festive.snowShade : Festive.snowWhite;
                ctx.beginPath();
                ctx.arc(x, y, size, 0, Math.PI * 2);
                ctx.fill();
            }
            ctx.globalAlpha = 1;
        }
    }
}
