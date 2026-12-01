import QtQuick
import "../theme"

// Cava-визуализатор: точки (по умолчанию), столбики или волна.
Canvas {
    id: root

    property var bars: []
    property string mode: "dots"
    property color color: MaterialTheme.primary
    property int columns: 15
    property int rows: 9

    antialiasing: true
    onBarsChanged: requestPaint()
    onModeChanged: requestPaint()
    onColorChanged: requestPaint()
    onColumnsChanged: requestPaint()
    onRowsChanged: requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()

    function valueAt(i) {
        const data = root.bars && root.bars.length ? root.bars : [0];
        return data[Math.min(data.length - 1, Math.max(0, i))] || 0;
    }

    onPaint: {
        const ctx = getContext("2d");
        ctx.reset();
        const data = root.bars && root.bars.length ? root.bars : [0];
        if (root.mode === "dots") {
            const dot = Math.max(2, Math.min(width / root.columns, height / root.rows) * 0.34);
            const stepX = width / root.columns;
            const stepY = height / root.rows;
            const mid = (root.rows - 1) / 2;
            for (let x = 0; x < root.columns; x++) {
                const v = root.valueAt(Math.floor(x * data.length / root.columns));
                for (let y = 0; y < root.rows; y++) {
                    const lit = Math.abs(y - mid) < v * (mid + 0.5);
                    ctx.beginPath();
                    ctx.arc(x * stepX + stepX / 2, y * stepY + stepY / 2, dot, 0, Math.PI * 2);
                    ctx.fillStyle = lit ? root.color : MaterialTheme.surfaceContainerHighest;
                    ctx.globalAlpha = lit ? 1 : 0.55;
                    ctx.fill();
                }
            }
            ctx.globalAlpha = 1;
            return;
        }

        if (root.mode === "bars") {
            const n = Math.max(4, data.length);
            const gap = Math.max(2, width / n * 0.25);
            const w = (width - gap * (n - 1)) / n;
            for (let i = 0; i < n; i++) {
                const h = Math.max(2, Math.min(1, data[i]) * height);
                ctx.fillStyle = root.color;
                ctx.fillRect(i * (w + gap), height - h, w, h);
            }
            return;
        }

        // wave
        ctx.lineWidth = 2;
        ctx.lineCap = "round";
        ctx.strokeStyle = root.color;
        const n = Math.max(2, data.length * 4);
        ctx.beginPath();
        for (let i = 0; i <= n; i++) {
            const t = i / n;
            const v = root.valueAt(Math.floor(t * data.length));
            const x = t * width;
            const y = height / 2 + (v * height / 2) * (i % 2 === 0 ? 1 : -1);
            if (i === 0) ctx.moveTo(x, y);
            else ctx.lineTo(x, y);
        }
        ctx.stroke();
    }
}
