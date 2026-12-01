import QtQuick
import "../theme"
import "../services"

// Гирлянда по кромке: маленькие лампочки, общий такт Festive.time.
Canvas {
    id: root

    property color lineColor: MaterialTheme.outlineVariant
    property real bulbSize: 2.4

    antialiasing: true
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()
    onBulbSizeChanged: requestPaint()

    Connections {
        target: Festive
        function onTimeChanged() { root.requestPaint(); }
        function onEnabledChanged() { root.requestPaint(); }
    }

    onPaint: {
        const ctx = getContext("2d");
        ctx.reset();
        if (!Festive.enabled || !Festive.decorations) return;
        ctx.lineWidth = 1;
        ctx.strokeStyle = root.lineColor;
        ctx.beginPath();
        ctx.moveTo(0, height / 2);
        ctx.lineTo(width, height / 2);
        ctx.stroke();

        const palette = [Festive.crimson, Festive.gold, Festive.ice, Festive.holly];
        const step = 22;
        const n = Math.max(1, Math.floor(width / step));
        for (let i = 0; i <= n; i++) {
            const x = i * step + step / 2;
            const twinkle = 0.55 + 0.45 * (0.5 + 0.5 * Math.sin(Festive.time * 3 + i * 0.9));
            ctx.globalAlpha = twinkle;
            ctx.fillStyle = palette[i % palette.length];
            ctx.beginPath();
            ctx.arc(x, height / 2, root.bulbSize, 0, Math.PI * 2);
            ctx.fill();
        }
        ctx.globalAlpha = 1;
    }
}
