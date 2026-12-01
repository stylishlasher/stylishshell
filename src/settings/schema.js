.pragma library

// Единый источник схемы настроек. UI генерируется из этого массива.
// type: bool | int | float | enum
// UI читает get(key), пишет через set(key, value), значения копятся в Settings.

var schema = [
    {
        key: "appearance.source",
        type: "enum",
        values: ["matugen", "manual"],
        default: "matugen",
        group: "appearance",
        label: "Palette source",
        hint: "matugen from the wallpaper, or manual presets"
    },
    {
        key: "appearance.preset",
        type: "enum",
        values: ["signal", "ocean", "violet", "rose", "amber", "forest", "ember", "mono"],
        default: "signal",
        group: "appearance",
        label: "Preset",
        hint: "manual theme presets, no matugen"
    },
    {
        key: "appearance.accent",
        type: "color",
        default: "#c6cc79",
        group: "appearance",
        label: "Accent",
        hint: "seed color for the manual palette"
    },
    {
        key: "appearance.mode",
        type: "enum",
        values: ["dark", "light"],
        default: "dark",
        group: "appearance",
        label: "Theme mode",
        hint: "matugen -m"
    },
    {
        key: "appearance.scheme",
        type: "enum",
        values: ["scheme-tonal-spot", "scheme-content", "scheme-expressive", "scheme-fidelity", "scheme-monochrome", "scheme-neutral", "scheme-vibrant"],
        default: "scheme-tonal-spot",
        group: "appearance",
        label: "Scheme",
        hint: "matugen -t"
    },
    {
        key: "appearance.contrast",
        type: "float",
        min: -1,
        max: 1,
        step: 0.1,
        default: 0,
        group: "appearance",
        label: "Contrast",
        hint: "negative softens, positive sharpens"
    },
    {
        key: "appearance.festive",
        type: "bool",
        default: false,
        group: "appearance",
        label: "New Year mode",
        hint: "snow, garland, frame lights"
    },
    {
        key: "frame.thickness",
        type: "int",
        min: 0,
        max: 4,
        step: 1,
        default: 3,
        unit: "px",
        group: "frame",
        label: "Frame thickness",
        hint: "0 turns the frame off"
    },
    {
        key: "frame.radius",
        type: "int",
        min: 0,
        max: 24,
        step: 2,
        default: 12,
        unit: "px",
        group: "frame",
        label: "Inner radius",
        hint: "corner radius inside the frame"
    },
    {
        key: "bar.showWorkspaces",
        type: "bool",
        default: true,
        group: "bar",
        label: "Workspace indicators",
        hint: "show 1..9 in the bar"
    },
    {
        key: "bar.showActiveWindow",
        type: "bool",
        default: true,
        group: "bar",
        label: "Active window",
        hint: "title and class in the bar"
    },
    {
        key: "bar.launcher",
        type: "bool",
        default: true,
        group: "bar",
        label: "Launcher logo",
        hint: "distro icon opens the launcher"
    },
    {
        key: "bar.settings",
        type: "bool",
        default: true,
        group: "bar",
        label: "Settings button",
        hint: "gear in the bar"
    },
    {
        key: "bar.power",
        type: "bool",
        default: true,
        group: "bar",
        label: "Power button",
        hint: "power menu"
    },
    {
        key: "bar.wifi",
        type: "bool",
        default: true,
        group: "bar",
        label: "Wi-Fi",
        hint: "network toggle"
    },
    {
        key: "bar.bluetooth",
        type: "bool",
        default: true,
        group: "bar",
        label: "Bluetooth",
        hint: "bluetooth toggle"
    },
    {
        key: "bar.overlay",
        type: "bool",
        default: true,
        group: "bar",
        label: "Game overlay",
        hint: "widgets button"
    },
    {
        key: "bar.gameMode",
        type: "bool",
        default: true,
        group: "bar",
        label: "Game Mode",
        hint: "animations/rounding/blur off"
    },
    {
        key: "bar.nightLight",
        type: "bool",
        default: true,
        group: "bar",
        label: "Night light",
        hint: "hyprsunset toggle"
    },
    {
        key: "bar.volume",
        type: "bool",
        default: true,
        group: "bar",
        label: "Volume",
        hint: "mute toggle"
    },
    {
        key: "bar.notifications",
        type: "bool",
        default: true,
        group: "bar",
        label: "Notifications",
        hint: "bell with count"
    },
    {
        key: "bar.battery",
        type: "bool",
        default: true,
        group: "bar",
        label: "Battery",
        hint: "percentage"
    },
    {
        key: "bar.mode",
        type: "enum",
        values: ["full", "island"],
        default: "full",
        group: "bar",
        label: "Bar mode",
        hint: "full width or compact island"
    },
    {
        key: "sidebar.side",
        type: "enum",
        values: ["left", "right"],
        default: "left",
        group: "sidebar",
        label: "Side",
        hint: "attach to the screen edge"
    },
    {
        key: "sidebar.width",
        type: "int",
        min: 300,
        max: 480,
        step: 20,
        unit: "px",
        default: 360,
        group: "sidebar",
        label: "Width",
        hint: "sidebar and dashboard inset"
    },
    {
        key: "sidebar.calendar",
        type: "bool",
        default: true,
        group: "sidebar",
        label: "Calendar",
        hint: "compact month at the bottom"
    },
    {
        key: "sidebar.media",
        type: "bool",
        default: true,
        group: "sidebar",
        label: "Media player",
        hint: "MPRIS card"
    },
    {
        key: "sidebar.notifications",
        type: "bool",
        default: true,
        group: "sidebar",
        label: "Notifications",
        hint: "tracked notifications"
    },
    {
        key: "sidebar.toggles",
        type: "bool",
        default: true,
        group: "sidebar",
        label: "Quick toggles",
        hint: "Wi-Fi, Bluetooth, DND, night light, game mode"
    },
    {
        key: "notifications.dnd",
        type: "bool",
        default: false,
        group: "notifications",
        label: "Do not disturb",
        hint: "drop new notifications"
    },
    {
        key: "wallpaper.transition",
        type: "enum",
        values: ["grow", "center", "any", "outer", "random", "wave", "wipe", "fade", "simple", "left", "right", "top", "bottom"],
        default: "grow",
        group: "wallpaper",
        label: "Transition",
        hint: "awww transition type"
    },
    {
        key: "wallpaper.fps",
        type: "int",
        min: 60,
        max: 240,
        step: 30,
        unit: "fps",
        default: 120,
        group: "wallpaper",
        label: "Transition FPS",
        hint: "higher is smoother"
    },
    {
        key: "wallpaper.duration",
        type: "float",
        min: 0.3,
        max: 2.5,
        step: 0.1,
        unit: "s",
        default: 1,
        group: "wallpaper",
        label: "Duration",
        hint: "transition length"
    },
    {
        key: "motion.reduce",
        type: "bool",
        default: false,
        group: "motion",
        label: "Reduce motion",
        hint: "accessibility; animations snap"
    },
    {
        key: "motion.speed",
        type: "float",
        min: 0.5,
        max: 2,
        step: 0.25,
        default: 1,
        unit: "x",
        group: "motion",
        label: "Speed",
        hint: "multiplier for every duration token"
    }
];

var groups = [
    { id: "appearance", label: "Appearance", glyph: "palette" },
    { id: "frame", label: "Frame & geometry", glyph: "crop_free" },
    { id: "bar", label: "Bar", glyph: "toolbar" },
    { id: "sidebar", label: "Sidebar", glyph: "side_navigation" },
    { id: "motion", label: "Motion", glyph: "animation" },
    { id: "notifications", label: "Notifications", glyph: "notifications" },
    { id: "wallpaper", label: "Wallpaper", glyph: "wallpaper" },
    { id: "keybinds", label: "Keybinds", glyph: "keyboard" },
    { id: "system", label: "System information", glyph: "info" }
];

function defaults() {
    var out = {};
    for (var i = 0; i < schema.length; i++) out[schema[i].key] = schema[i].default;
    return out;
}

function entry(key) {
    for (var i = 0; i < schema.length; i++) if (schema[i].key === key) return schema[i];
    return null;
}

function forGroup(group) {
    var out = [];
    for (var i = 0; i < schema.length; i++) if (schema[i].group === group) out.push(schema[i]);
    return out;
}

function clamp(value, min, max) {
    if (value < min) return min;
    if (value > max) return max;
    return value;
}
