# StylishShell

🇷🇺 [Русский](README.ru.md) · 🇬🇧 English

**SIGNAL** — a Quickshell dashboard for Hyprland: strict Material You from the wallpaper (matugen), glyph-rice geometry (dense surfaces merged into screen edges, dot-matrix) and Serpantinum atmosphere (edge-anchored panels, seasonal layer).

> Active development: phases 0–9 are implemented, UI/UX polish is ongoing.

## Features

- **Bar, Frame and Pulse line:** configurable bar (side, full / compact island, module order), perimeter frame (thickness, inner radius), music-driven pulse along the edge.
- **Sidebar:** grouped notifications with actions, quick toggles (Wi‑Fi, Bluetooth, DND, New Year, Game Mode, theme/wallpaper), volume/brightness, compact media block.
- **Dashboard:** Overview / Media / Performance / Weather — dot-matrix clock, open-meteo weather, calendar, player with visualizer, CPU/GPU/RAM/disk/network sparklines.
- **Widgets:** manifest-based registry with an on-desktop edit mode (drag, resize, grid, persistence).
- **Game panel** (`Super+Shift+G`): crosshair, PipeWire app mixer, resource HUD, recording/replay, notes, pinned image, Game Mode with compositor state restore.
- **Settings:** schema-driven sections, generated UI, search, live preview, import/export, hot reload.
- **Launcher, overview, lock screen, power menu, cheat sheet, F-keys, clipboard/emoji.**
- **Visualizer** on a shared `cava` stream and a **New Year mode** that fully stops in idle.
- **Multi-compositor:** `Compositor` layer with Hyprland, MangoWC (`mmsg`) and Niri (`niri msg --json`) backends.

## Requirements

- Arch Linux or derivative (packages from `extra`/AUR).
- Quickshell ≥ 0.3.2 (Qt 6.12), Hyprland ≥ 0.57 (Lua config).
- Base: `quickshell`, `hyprland`, `pipewire`/`wireplumber`, `xdg-desktop-portal-hyprland`, `matugen`, `cava`, `awww`, `playerctl`, `brightnessctl`, `wl-clipboard`, `cliphist`, `grim`, `slurp`, `wf-recorder`, `jq`, `python`, `imagemagick`, `ffmpeg`, `kitty`, `noto-fonts`, `ttf-jetbrains-mono-nerd`.
- Optional: `gpu-screen-recorder`, `networkmanager`, `bluez`, `upower`.

## Install

```bash
git clone https://github.com/stylishlasher/stylishshell.git
cd stylishshell
./install.sh --link      # or --copy
```

Add autostart to Hyprland (Lua, e.g. `~/.config/hypr/custom/execs.lua`):

```lua
hl.on("hyprland.start", function()
    hl.exec_cmd("$HOME/.local/bin/stylishshell-session")
end)
```

Then:

```bash
hyprctl reload
~/.local/bin/stylishshell-session
```

`install.sh --uninstall` removes the shell and launchers; state in `~/.local/state/stylishshell` is kept.

## Default keybinds

| Combo | Action |
|---|---|
| `Super+R`, `Alt+Space` | Launcher |
| `Super+A` | Sidebar |
| `Super+0` | Overview |
| `Super+U` | Settings |
| `Super+W` | Wallpaper |
| `Super+L` | Lock screen |
| `Super+Shift+G` | Game panel |
| `Super+Escape` | Power menu |
| `Super+Period` | Emoji |
| `Super+V` | Clipboard |
| `Super+/` | Cheat sheet |
| `F1`–`F12` | F-keys |

## Layout

```
src/        QML shell (components, panels, widgets, services, theme, compositor)
bin/        stylishshell-session, stylishshell-binds, stylishshell-setup
docs/       DESIGN.md — architecture and decisions
install.sh  install/uninstall
```

## Credits

Geometry and inspiration: [glyph-rice](https://github.com/Nebelung-cloud/glyph-rice), [serpantinum](https://github.com/ilyamiro/serpantinum), [end-4/dots-hyprland](https://github.com/end-4/dots-hyprland), [quickshell](https://quickshell.org).

## License

AGPL-3.0. See [LICENSE](LICENSE).
