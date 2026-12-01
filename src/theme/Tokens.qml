pragma Singleton

import QtQuick
import Quickshell

// Токены дизайн-системы: сетка, радиусы, типографика, базовые метрики каркаса.
// Всё, что не цвет и не длительность, живёт здесь. UI читает только токены.
Item {
    id: root

    readonly property int designWidth: 1920
    readonly property int designHeight: 1080

    // ---- сетка ----
    readonly property int space2: 2
    readonly property int space4: 4
    readonly property int space6: 6
    readonly property int space8: 8
    readonly property int space12: 12
    readonly property int space16: 16
    readonly property int space20: 20
    readonly property int space24: 24
    readonly property int space32: 32
    readonly property int space40: 40
    readonly property int space48: 48
    readonly property int space64: 64

    // ---- радиусы: 0 / 6 / 12 / 18 / 24 / pill ----
    // square включается Game Mode: весь UI становится прямоугольным.
    property bool square: false
    readonly property int radius0: 0
    readonly property int radius6: root.square ? 0 : 6
    readonly property int radius12: root.square ? 0 : 12
    readonly property int radius18: root.square ? 0 : 18
    readonly property int radius24: root.square ? 0 : 24
    readonly property int radiusPill: -1

    function nestedRadius(outer, inset) {
        return Math.max(0, outer - Math.max(0, inset));
    }

    function radius(token, size) {
        if (root.square) return 0;
        return token === root.radiusPill ? Math.max(0, size) / 2 : token;
    }

    // ---- типографика ----
    readonly property string fontDisplay: "Doto"
    readonly property string fontUi: "Space Grotesk"
    readonly property string fontMono: "Space Mono"
    readonly property string fontIcon: "JetBrainsMono Nerd Font"

    readonly property int font11: 11
    readonly property int font12: 12
    readonly property int font14: 14
    readonly property int font16: 16
    readonly property int font20: 20
    readonly property int font28: 28
    readonly property int font56: 56
    readonly property int font96: 96
    readonly property int font140: 140

    readonly property real labelTracking: 0.14

    // ---- каркас ----
    readonly property int frameThickness: 3
    readonly property int frameRadius: 12
    readonly property int barHeight: 40
    readonly property int barIslandHeight: 34
    readonly property int barIslandGap: 4
    readonly property int sidebarWidth: 360
    readonly property int sidebarWidthCompact: 240
    readonly property int dashboardWidth: 680
    readonly property int launcherWidth: 640
    readonly property int panelFreeRadius: 18
    readonly property int iconSm: 14
    readonly property int iconMd: 18
    readonly property int iconLg: 24

    // ---- масштаб ----
    // Дизайн-холст 1920×1080, но реальный экран может быть 16:10.
    // Берём минимум, чтобы контент гарантированно влезал; клампим разумно.
    function scaleFor(screen) {
        if (!screen || !screen.width || !screen.height) return 1;
        return Math.max(0.75, Math.min(3.0, Math.min(screen.width / root.designWidth, screen.height / root.designHeight)));
    }

    function scaleForSize(w, h) {
        if (!w || !h) return 1;
        return Math.max(0.75, Math.min(3.0, Math.min(w / root.designWidth, h / root.designHeight)));
    }

    function s(value, screen) {
        return Math.round(value * root.scaleFor(screen));
    }

    function px(value, screen) {
        return root.s(value, screen);
    }

    // Целочисленная граница, чтобы на дробном масштабе не появлялись 1px-щели.
    function snap(value) {
        return Math.round(value);
    }
}
