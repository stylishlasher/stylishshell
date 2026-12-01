import QtQuick
import "../theme"

// Мини-график для Performance: нормализует значения и рисует линию.
Canvas {
    id: root

    property var values: []
    property color lineColor: MaterialTheme.primary
    property real lineWidth: 1.5
    property bool fill: false

    antialiasing: true
    onValuesChanged: requestPaint()
    onLineColorChanged: requestPaint()
    onLineWidthChanged: requestPaint()
    onFillChanged: requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()

    onPaint: {
        const ctx = getContext("2d");
        ctx.reset();
        const data = root.values && root.values.length ? root.values : [0, 0];
        let max = 0;
        for (let i = 0; i < data.length; i++) max = Math.max(max, Number(data[i]) || 0);
        if (max <= 0) max = 1;
        const n = Math.max(2, data.length);
        const step = width / Math.max(1, n - 1);
        ctx.lineWidth = root.lineWidth;
        ctx.lineJoin = "round";
        ctx.lineCap = "round";
        ctx.strokeStyle = root.lineColor;

        ctx.beginPath();
        for (let i = 0; i < n; i++) {
            const v = Math.max(0, Math.min(1, (Number(data[Math.min(i, data.length - 1)]) || 0) / max));
            const x = i * step;
            const y = height - v * (height - 3) - 1;
            if (i === 0) ctx.moveTo(x, y);
            else ctx.lineTo(x, y);
        }
        ctx.stroke();

        if (root.fill) {
            ctx.lineTo(width, height);
            ctx.lineTo(0, height);
            ctx.closePath();
            ctx.fillStyle = MaterialTheme.alpha(root.lineColor, 0.12);
            ctx.fill();
        }
    }
}
