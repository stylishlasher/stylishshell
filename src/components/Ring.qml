import QtQuick
import "../theme"

// Кольцо из точек: горит доля f. Чистый Canvas, без таймеров.
Canvas {
    id: root

    property real f: 0
    property int n: 32
    property real dotSize: 4
    property color inkFor: MaterialTheme.primary
    property color offColor: MaterialTheme.surfaceContainerHighest

    antialiasing: true
    onFChanged: requestPaint()
    onNChanged: requestPaint()
    onDotSizeChanged: requestPaint()
    onInkForChanged: requestPaint()
    onOffColorChanged: requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()

    onPaint: {
        const ctx = getContext("2d");
        ctx.reset();
        const cx = width / 2;
        const cy = height / 2;
        const r = Math.max(0, Math.min(width, height) / 2 - root.dotSize);
        const lit = Math.round(root.n * Math.max(0, Math.min(1, root.f)));
        for (let i = 0; i < root.n; i++) {
            const a = -Math.PI / 2 + (i / root.n) * Math.PI * 2;
            ctx.beginPath();
            ctx.arc(cx + Math.cos(a) * r, cy + Math.sin(a) * r, root.dotSize / 2, 0, Math.PI * 2);
            ctx.fillStyle = i < lit ? root.inkFor : root.offColor;
            ctx.fill();
        }
    }
}
