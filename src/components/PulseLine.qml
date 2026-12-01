import QtQuick
import "../theme"

// Pulse line: общая cava-волна по краю Frame/бара.
// Компонент только рисует; процесс cava живёт в сервисе и запускается по требованию.
Canvas {
    id: root

    property var bars: []
    property real phase: 0
    property bool vertical: false
    property real amplitude: 2
    property real lineWidth: 1.5
    property color lineColor: MaterialTheme.primary

    antialiasing: true
    onBarsChanged: requestPaint()
    onPhaseChanged: requestPaint()
    onVerticalChanged: requestPaint()
    onAmplitudeChanged: requestPaint()
    onLineWidthChanged: requestPaint()
    onLineColorChanged: requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()

    onPaint: {
        const ctx = getContext("2d");
        ctx.reset();
        ctx.lineWidth = root.lineWidth;
        ctx.lineCap = "round";
        ctx.lineJoin = "round";
        ctx.strokeStyle = root.lineColor;

        const data = root.bars && root.bars.length ? root.bars : [0];
        const len = root.vertical ? height : width;
        const steps = Math.max(2, Math.min(160, Math.round(len / 6)));
        const mid = (root.vertical ? width : height) / 2;

        ctx.beginPath();
        for (let i = 0; i <= steps; i++) {
            const t = i / steps;
            const v = data[Math.min(data.length - 1, Math.floor(t * data.length))] || 0;
            const wave = Math.sin(t * Math.PI * 4 + root.phase * Math.PI * 2) * 0.35 + 0.65;
            const d = (root.vertical ? t * height : t * width);
            const off = mid + (v * wave * root.amplitude) * (i % 2 === 0 ? 1 : -1);
            if (i === 0) ctx.moveTo(root.vertical ? off : d, root.vertical ? d : off);
            else ctx.lineTo(root.vertical ? off : d, root.vertical ? d : off);
        }
        ctx.stroke();
    }
}
