.pragma library

// Ручные темы: строим полный набор ролей Material You из одного акцента,
// без matugen. Пресеты — просто акценты; можно ввести свой hex.

var presets = [
    { id: "signal", name: "Signal", accent: "#c6cc79" },
    { id: "ocean", name: "Ocean", accent: "#8ccff0" },
    { id: "violet", name: "Violet", accent: "#c7c2ea" },
    { id: "rose", name: "Rose", accent: "#f2b8c6" },
    { id: "amber", name: "Amber", accent: "#f0b95c" },
    { id: "forest", name: "Forest", accent: "#9ecb8f" },
    { id: "ember", name: "Ember", accent: "#ef8f6a" },
    { id: "mono", name: "Mono", accent: "#cfcfcf" }
];

function accentFor(id) {
    for (var i = 0; i < presets.length; i++) if (presets[i].id === id) return presets[i].accent;
    return "#c6cc79";
}

function clamp(v, a, b) { return v < a ? a : (v > b ? b : v); }

function hexToRgb(hex) {
    var h = String(hex || "").replace("#", "").trim();
    if (h.length === 3) h = h[0] + h[0] + h[1] + h[1] + h[2] + h[2];
    if (h.length !== 6 || !/^[0-9a-fA-F]{6}$/.test(h)) h = "c6cc79";
    return {
        r: parseInt(h.slice(0, 2), 16) / 255,
        g: parseInt(h.slice(2, 4), 16) / 255,
        b: parseInt(h.slice(4, 6), 16) / 255
    };
}

function rgbToHsl(c) {
    var max = Math.max(c.r, c.g, c.b), min = Math.min(c.r, c.g, c.b);
    var h = 0, s = 0, l = (max + min) / 2;
    var d = max - min;
    if (d !== 0) {
        s = l > 0.5 ? d / (2 - max - min) : d / (max + min);
        if (max === c.r) h = (c.g - c.b) / d + (c.g < c.b ? 6 : 0);
        else if (max === c.g) h = (c.b - c.r) / d + 2;
        else h = (c.r - c.g) / d + 4;
        h /= 6;
    }
    return { h: h * 360, s: s, l: l };
}

function hue2rgb(p, q, t) {
    if (t < 0) t += 1;
    if (t > 1) t -= 1;
    if (t < 1 / 6) return p + (q - p) * 6 * t;
    if (t < 1 / 2) return q;
    if (t < 2 / 3) return p + (q - p) * (2 / 3 - t) * 6;
    return p;
}

function hslToHex(h, s, l) {
    h = ((h % 360) + 360) % 360 / 360;
    s = clamp(s, 0, 1);
    l = clamp(l, 0, 1);
    var r, g, b;
    if (s === 0) r = g = b = l;
    else {
        var q = l < 0.5 ? l * (1 + s) : l + s - l * s;
        var p = 2 * l - q;
        r = hue2rgb(p, q, h + 1 / 3);
        g = hue2rgb(p, q, h);
        b = hue2rgb(p, q, h - 1 / 3);
    }
    function two(v) { var x = Math.round(v * 255).toString(16); return x.length === 1 ? "0" + x : x; }
    return "#" + two(r) + two(g) + two(b);
}

function tone(h, s, l) { return hslToHex(h, s, l); }

function lum(hex) {
    var c = hexToRgb(hex);
    function f(v) { return v <= 0.03928 ? v / 12.92 : Math.pow((v + 0.055) / 1.055, 2.4); }
    return 0.2126 * f(c.r) + 0.7152 * f(c.g) + 0.0722 * f(c.b);
}

function ink(hex) { return lum(hex) > 0.42 ? "#10120f" : "#f7f7f2"; }

function build(accentHex, dark) {
    var a = rgbToHsl(hexToRgb(accentHex));
    var h = a.h, sat = Math.max(0.18, a.s);
    var secH = h + 14, terH = h + 60;

    var surface = tone(h, dark ? 0.06 : 0.14, dark ? 0.105 : 0.975);
    var surfaceLowest = tone(h, dark ? 0.08 : 0.10, dark ? 0.055 : 0.995);
    var surfaceLow = tone(h, dark ? 0.07 : 0.12, dark ? 0.085 : 0.950);
    var surfaceContainer = tone(h, dark ? 0.06 : 0.14, dark ? 0.125 : 0.925);
    var surfaceHigh = tone(h, dark ? 0.06 : 0.14, dark ? 0.165 : 0.895);
    var surfaceHighest = tone(h, dark ? 0.05 : 0.14, dark ? 0.205 : 0.860);
    var surfaceDim = tone(h, dark ? 0.06 : 0.12, dark ? 0.080 : 0.885);
    var surfaceBright = tone(h, dark ? 0.05 : 0.12, dark ? 0.270 : 0.995);
    var onSurface = tone(h, dark ? 0.04 : 0.08, dark ? 0.930 : 0.130);
    var onVariant = tone(h, dark ? 0.06 : 0.10, dark ? 0.730 : 0.370);
    var outline = tone(h, dark ? 0.07 : 0.10, dark ? 0.500 : 0.510);
    var outlineVariant = tone(h, dark ? 0.06 : 0.10, dark ? 0.300 : 0.800);
    var variant = tone(h, dark ? 0.10 : 0.14, dark ? 0.230 : 0.820);

    var primary = tone(h, clamp(sat, 0.45, 0.95), dark ? 0.760 : 0.380);
    var primaryC = tone(h, 0.42, dark ? 0.285 : 0.880);
    var onPrimary = ink(primary);
    var onPrimaryC = ink(primaryC);
    var secondary = tone(secH, Math.max(0.25, sat * 0.55), dark ? 0.700 : 0.400);
    var secondaryC = tone(secH, 0.30, dark ? 0.280 : 0.900);
    var tertiary = tone(terH, Math.max(0.25, sat * 0.70), dark ? 0.720 : 0.420);
    var tertiaryC = tone(terH, 0.32, dark ? 0.290 : 0.905);

    var error = dark ? "#ff8a80" : "#b3261e";
    var errorC = dark ? "#5c1f1f" : "#ffdad6";

    var roles = {
        background: surface,
        on_background: onSurface,
        surface: surface,
        surface_dim: surfaceDim,
        surface_bright: surfaceBright,
        surface_container_lowest: surfaceLowest,
        surface_container_low: surfaceLow,
        surface_container: surfaceContainer,
        surface_container_high: surfaceHigh,
        surface_container_highest: surfaceHighest,
        surface_variant: variant,
        surface_tint: primary,
        on_surface: onSurface,
        on_surface_variant: onVariant,
        outline: outline,
        outline_variant: outlineVariant,
        inverse_surface: dark ? onSurface : tone(h, 0.12, 0.180),
        inverse_on_surface: dark ? surface : tone(h, 0.10, 0.965),
        inverse_primary: dark ? tone(h, 0.55, 0.400) : tone(h, 0.55, 0.800),
        scrim: "#000000",
        shadow: "#000000",
        source_color: accentHex,

        primary: primary,
        on_primary: onPrimary,
        primary_container: primaryC,
        on_primary_container: onPrimaryC,
        primary_fixed: tone(h, 0.55, 0.860),
        primary_fixed_dim: tone(h, 0.50, 0.760),
        on_primary_fixed: tone(h, 0.45, 0.160),
        on_primary_fixed_variant: tone(h, 0.40, 0.340),

        secondary: secondary,
        on_secondary: ink(secondary),
        secondary_container: secondaryC,
        on_secondary_container: ink(secondaryC),
        secondary_fixed: tone(secH, 0.40, 0.860),
        secondary_fixed_dim: tone(secH, 0.35, 0.760),
        on_secondary_fixed: tone(secH, 0.30, 0.160),
        on_secondary_fixed_variant: tone(secH, 0.30, 0.340),

        tertiary: tertiary,
        on_tertiary: ink(tertiary),
        tertiary_container: tertiaryC,
        on_tertiary_container: ink(tertiaryC),
        tertiary_fixed: tone(terH, 0.45, 0.860),
        tertiary_fixed_dim: tone(terH, 0.40, 0.760),
        on_tertiary_fixed: tone(terH, 0.30, 0.160),
        on_tertiary_fixed_variant: tone(terH, 0.30, 0.340),

        error: error,
        on_error: ink(error),
        error_container: errorC,
        on_error_container: ink(errorC)
    };

    var colors = {};
    for (var key in roles) colors[key] = { default: { color: roles[key] } };
    return { is_dark_mode: !!dark, colors: colors };
}
