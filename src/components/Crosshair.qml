import QtQuick
import "../theme"

// Click-through прицел: cross / dot / circle.
Canvas {
    id: root

    property string style: "cross"
    property color color: MaterialTheme.primary
    property real size: 40
    property real thickness: 2
    property real gap: 6
    property bool dot: true

    width: size * 2 + 20
    height: width
    antialiasing: true
    onStyleChanged: requestPaint()
    onColorChanged: requestPaint()
    onSizeChanged: requestPaint()
    onThicknessChanged: requestPaint()
    onGapChanged: requestPaint()
    onDotChanged: requestPaint()
    onWidthChanged: requestPaint()

    onPaint: {
        const ctx = getContext("2d");
        ctx.reset();
        const cx = width / 2;
        const cy = height / 2;
        ctx.strokeStyle = root.color;
        ctx.fillStyle = root.color;
        ctx.lineWidth = root.thickness;
        ctx.lineCap = "round";

        if (root.style === "dot") {
            ctx.beginPath();
            ctx.arc(cx, cy, Math.max(1.5, root.thickness), 0, Math.PI * 2);
            ctx.fill();
            return;
        }

        if (root.style === "circle") {
            ctx.beginPath();
            ctx.arc(cx, cy, root.size / 2, 0, Math.PI * 2);
            ctx.stroke();
            ctx.beginPath();
            ctx.arc(cx, cy, Math.max(1.2, root.thickness * 0.6), 0, Math.PI * 2);
            ctx.fill();
            return;
        }

        ctx.beginPath();
        ctx.moveTo(cx - root.gap - root.size / 2, cy); ctx.lineTo(cx - root.gap, cy);
        ctx.moveTo(cx + root.gap, cy); ctx.lineTo(cx + root.gap + root.size / 2, cy);
        ctx.moveTo(cx, cy - root.gap - root.size / 2); ctx.lineTo(cx, cy - root.gap);
        ctx.moveTo(cx, cy + root.gap); ctx.lineTo(cx, cy + root.gap + root.size / 2);
        ctx.stroke();
        if (root.dot) {
            ctx.beginPath();
            ctx.arc(cx, cy, Math.max(1.2, root.thickness * 0.6), 0, Math.PI * 2);
            ctx.fill();
        }
    }
}
