pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Material You: единственный источник цвета для всего UI.
// Живая палитра — из $XDG_STATE_HOME/stylishshell/palette.json (её пишет matugen).
// Пока файла нет / matugen упал — встроенный fallback, чтобы шелл никогда не мигал.
Item {
    id: root

    readonly property string stateDir: (Quickshell.env("XDG_STATE_HOME") || (Quickshell.env("HOME") + "/.local/state")) + "/stylishshell"
    readonly property string palettePath: root.stateDir + "/palette.json"

    property bool generated: false
    property var palette: ({ colors: {} })

    // Минимальная карта на случай, если не загрузился даже fallback-файл.
    readonly property var fallbackColors: ({
        background: "#0f1417",
        error: "#ffb4ab",
        error_container: "#93000a",
        inverse_on_surface: "#2c3134",
        inverse_primary: "#146683",
        inverse_surface: "#dfe3e7",
        on_background: "#dfe3e7",
        on_error: "#690005",
        on_error_container: "#ffdad6",
        on_primary: "#003546",
        on_primary_container: "#bee9ff",
        on_primary_fixed: "#001f2a",
        on_primary_fixed_variant: "#004d65",
        on_secondary: "#1f333d",
        on_secondary_container: "#d0e6f2",
        on_secondary_fixed: "#081e27",
        on_secondary_fixed_variant: "#354a54",
        on_surface: "#dfe3e7",
        on_surface_variant: "#c0c8cd",
        on_tertiary: "#2f2d4c",
        on_tertiary_container: "#e4dfff",
        on_tertiary_fixed: "#1a1836",
        on_tertiary_fixed_variant: "#464364",
        outline: "#8a9297",
        outline_variant: "#40484c",
        primary: "#8ccff0",
        primary_container: "#004d65",
        primary_fixed: "#bee9ff",
        primary_fixed_dim: "#8ccff0",
        scrim: "#000000",
        secondary: "#b4cad6",
        secondary_container: "#354a54",
        secondary_fixed: "#d0e6f2",
        secondary_fixed_dim: "#b4cad6",
        shadow: "#000000",
        source_color: "#72d4ff",
        surface: "#0f1417",
        surface_bright: "#353a3d",
        surface_container: "#1b2023",
        surface_container_high: "#262b2e",
        surface_container_highest: "#303538",
        surface_container_low: "#171c1f",
        surface_container_lowest: "#0a0f12",
        surface_dim: "#0f1417",
        surface_tint: "#8ccff0",
        surface_variant: "#40484c",
        tertiary: "#c7c2ea",
        tertiary_container: "#464364",
        tertiary_fixed: "#e4dfff",
        tertiary_fixed_dim: "#c7c2ea"
    })

    function _readPalette() {
        let text = "";
        try { text = live.text(); } catch (e) { text = ""; }
        if (text && text.length > 1) {
            try {
                const parsed = JSON.parse(text);
                if (parsed && parsed.colors) {
                    root.palette = parsed;
                    return;
                }
            } catch (e) {}
        }
        try {
            const fallbackText = fallback.text();
            if (fallbackText && fallbackText.length > 1) {
                const parsed = JSON.parse(fallbackText);
                if (parsed && parsed.colors) {
                    root.palette = parsed;
                    return;
                }
            }
        } catch (e) {}
        root.palette = ({ colors: {} });
    }

    readonly property var colors: (root.palette && root.palette.colors) ? root.palette.colors : ({})
    readonly property bool dark: root.palette && root.palette.is_dark_mode !== undefined ? root.palette.is_dark_mode : true
    readonly property string source: {
        if (!live.loaded) return "fallback";
        try { return live.text().length > 2 ? "matugen" : "fallback"; } catch (e) { return "fallback"; }
    }

    function _role(name) {
        const entry = root.colors[name];
        if (entry) {
            const d = entry.default || entry.dark || entry.light;
            if (d) {
                const v = d.color || d.hex;
                if (v) return v;
            }
        }
        return root.fallbackColors[name] || "#ff00ff";
    }

    // ---- Primary ----
    readonly property color primary: root._role("primary")
    readonly property color primaryInk: root._role("on_primary")
    readonly property color primaryContainer: root._role("primary_container")
    readonly property color primaryContainerInk: root._role("on_primary_container")
    readonly property color primaryFixed: root._role("primary_fixed")
    readonly property color primaryFixedDim: root._role("primary_fixed_dim")
    readonly property color primaryFixedInk: root._role("on_primary_fixed")
    readonly property color primaryFixedVariantInk: root._role("on_primary_fixed_variant")

    // ---- Secondary ----
    readonly property color secondary: root._role("secondary")
    readonly property color secondaryInk: root._role("on_secondary")
    readonly property color secondaryContainer: root._role("secondary_container")
    readonly property color secondaryContainerInk: root._role("on_secondary_container")
    readonly property color secondaryFixed: root._role("secondary_fixed")
    readonly property color secondaryFixedDim: root._role("secondary_fixed_dim")
    readonly property color secondaryFixedInk: root._role("on_secondary_fixed")
    readonly property color secondaryFixedVariantInk: root._role("on_secondary_fixed_variant")

    // ---- Tertiary ----
    readonly property color tertiary: root._role("tertiary")
    readonly property color tertiaryInk: root._role("on_tertiary")
    readonly property color tertiaryContainer: root._role("tertiary_container")
    readonly property color tertiaryContainerInk: root._role("on_tertiary_container")
    readonly property color tertiaryFixed: root._role("tertiary_fixed")
    readonly property color tertiaryFixedDim: root._role("tertiary_fixed_dim")
    readonly property color tertiaryFixedInk: root._role("on_tertiary_fixed")
    readonly property color tertiaryFixedVariantInk: root._role("on_tertiary_fixed_variant")

    // ---- Error ----
    readonly property color error: root._role("error")
    readonly property color errorInk: root._role("on_error")
    readonly property color errorContainer: root._role("error_container")
    readonly property color errorContainerInk: root._role("on_error_container")

    // ---- Surface ----
    readonly property color surface: root._role("surface")
    readonly property color surfaceInk: root._role("on_surface")
    readonly property color surfaceDim: root._role("surface_dim")
    readonly property color surfaceBright: root._role("surface_bright")
    readonly property color surfaceContainerLowest: root._role("surface_container_lowest")
    readonly property color surfaceContainerLow: root._role("surface_container_low")
    readonly property color surfaceContainer: root._role("surface_container")
    readonly property color surfaceContainerHigh: root._role("surface_container_high")
    readonly property color surfaceContainerHighest: root._role("surface_container_highest")
    readonly property color surfaceVariant: root._role("surface_variant")
    readonly property color surfaceVariantInk: root._role("on_surface_variant")

    // ---- Inverse ----
    readonly property color inverseSurface: root._role("inverse_surface")
    readonly property color inverseSurfaceInk: root._role("inverse_on_surface")
    readonly property color inversePrimary: root._role("inverse_primary")

    // ---- Lines / system ----
    readonly property color outline: root._role("outline")
    readonly property color outlineVariant: root._role("outline_variant")
    readonly property color shadow: root._role("shadow")
    readonly property color scrim: root._role("scrim")
    readonly property color surfaceTint: root._role("surface_tint")
    readonly property color background: root._role("background")
    readonly property color backgroundInk: root._role("on_background")
    readonly property color sourceColor: root._role("source_color")

    // ---- Surface ladder ----
    // 0 — подложка, 1 — sidebar, 2 — bar/панели, 3 — карточки, 4 — hover/active.
    function surfaceFor(level) {
        switch (level) {
        case 0: return root.surfaceContainerLowest;
        case 1: return root.surfaceContainerLow;
        case 2: return root.surfaceContainer;
        case 3: return root.surfaceContainerHigh;
        case 4: return root.surfaceContainerHighest;
        default: return root.surfaceContainer;
        }
    }

    function alpha(c, a) {
        return Qt.rgba(c.r, c.g, c.b, a);
    }

    readonly property color hoverLayer: root.alpha(root.surfaceInk, 0.08)
    readonly property color focusLayer: root.alpha(root.surfaceInk, 0.12)
    readonly property color pressedLayer: root.alpha(root.surfaceInk, 0.12)
    readonly property color selectedLayer: root.alpha(root.primary, 0.12)
    readonly property color disabledLayer: root.alpha(root.surfaceInk, 0.38)

    function inkFor(c) {
        // WCAG-порог: что читается поверх заливки — чёрное или белое.
        // Компоненты QML-цвета могут прийти как 0…1 или 0…255 — нормализуем.
        const n = v => v > 1 ? v / 255 : v;
        const f = v => v <= 0.04045 ? v / 12.92 : Math.pow((v + 0.055) / 1.055, 2.4);
        const lum = 0.2126 * f(n(c.r)) + 0.7152 * f(n(c.g)) + 0.0722 * f(n(c.b));
        return lum > 0.35 ? Qt.rgba(0, 0, 0, 1) : Qt.rgba(1, 1, 1, 1);
    }

    function markGenerated() {
        root.generated = true;
        root.reload();
    }

    function reload() {
        live.reload();
        root._readPalette();
    }

    Component.onCompleted: root._readPalette()

    FileView {
        id: live
        path: root.palettePath
        watchChanges: true
        printErrors: false
        onFileChanged: { live.reload(); root._readPalette(); }
        onLoaded: root._readPalette()
        onLoadFailed: root._readPalette()
    }

    FileView {
        id: fallback
        path: Qt.resolvedUrl("palette-fallback.json")
        blockLoading: true
        printErrors: false
        onLoaded: root._readPalette()
    }
}
