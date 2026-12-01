import QtQuick
import "../theme"
import "../services"

// Угловые огни/иней для Frame: рисуется поверх полосы, не влияет на layout.
Canvas {
    id: root

    antialiasing: true
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()

    Connections {
        target: Festive
        function onTimeChanged() { root.requestPaint(); }
        function onEnabledChanged() { root.requestPaint(); }
    }

    onPaint: {
        const ctx = getContext("2d");
        ctx.reset();
        if (!Festive.enabled || !Festive.decorations) return;
        const palette = [Festive.crimson, Festive.gold, Festive.ice, Festive.holly];
        const corners = [
            [12, 12, 0], [width - 12, 12, 1],
            [12, height - 12, 2], [width - 12, height - 12, 3]
        ];
        for (let i = 0; i < corners.length; i++) {
            const p = corners[i];
            const twinkle = 0.55 + 0.45 * (0.5 + 0.5 * Math.sin(Festive.time * 2.4 + i));
            ctx.globalAlpha = twinkle;
            ctx.fillStyle = palette[i % palette.length];
            ctx.beginPath();
            ctx.arc(p[0], p[1], 2.2, 0, Math.PI * 2);
            ctx.fill();
        }
        ctx.globalAlpha = 1;
    }
}
