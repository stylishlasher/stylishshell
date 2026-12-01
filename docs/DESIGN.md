# StylishShell — architecture

Status: phases 0–9 implemented; UI/UX polish and packaging are ongoing.

## 1. Vision

**SIGNAL** is a Quickshell dashboard for Hyprland with:

- **Material You colour** as the primary system: wallpaper palette via `matugen`, full M3 role set, tonal surfaces instead of borders;
- **glyph-rice geometry**: dense monolithic panels merged into the screen edge or the perimeter `Frame`, no floating cards, no full-screen blur behind menus;
- **Serpantinum atmosphere**: edge-anchored panels, a shared `cava` stream, an optional seasonal layer.

The key rule: a panel continues the screen edge (or the `Frame`), it does not sit on the wallpaper as a card.

## 2. Visual rules

- **Surfaces:** tonal steps `surfaceContainerLowest` → `Highest`; a 1px `outlineVariant` only for focus, dividers and active state.
- **Radii:** token scale `0 / 6 / 12 / 18 / 24 / pill`; nested radius = outer − padding; outer corners touching an edge or the `Frame` are `0`.
- **Type:** dot-matrix for large numbers/metrics, grotesk for UI, mono for data. Scale `11 / 12 / 14 / 16 / 20 / 28 / 56`.
- **Motion:** `fast 120ms`, `normal 220ms`, `slow 380ms`; emphasized-decelerate and spring for panels. No linear animations. A speed multiplier and a reduce-motion switch live in settings.
- **Frame:** a thin perimeter frame with configurable thickness (`0` = off) and inner radius (`0` = sharp corners).
- **Pulse line:** a thin line along the bar/`Frame` edge driven by the shared visualizer stream.

## 3. Source layout

```
src/
  shell.qml            entry point and panel wiring
  components/          shared primitives (Surface, Stage, Num, PulseLine, Visualizer, ...)
  layout/              screen frame, bar, sidebar, dashboard host
  panels/              bar, sidebar, dashboard, launcher, overview, lock, power, game
  widgets/             widget registry + MVP widgets
  services/            Settings, ThemeGenerator, Players, Weather, SystemInfo, Cava, ...
  theme/               Tokens, MaterialTheme, Motion
  compositor/          Compositor singleton + Hyprland / Mango / Niri backends
  game/                game overlay, widgets, store
  settings/            schema-driven settings UI
```

UI talks to the compositor only through `Compositor`. Backends implement the same interface (monitors, workspaces, windows, active window, layout, actions, `capabilities`).

## 4. Theme pipeline

1. `matugen` generates the M3 palette from the current wallpaper.
2. `MaterialTheme` exposes the roles; `Tokens` holds geometry, radii, type and spacing.
3. Components consume roles, never raw colours. Static presets (dark/light SIGNAL, custom accent) remain an alternative to Material You.

## 5. Performance

- Hidden panels are `LazyLoader`/`Loader`-gated.
- No timers, animations or subprocesses while idle.
- The seasonal layer stops completely when hidden or disabled.
- Idle shell target: ~0% CPU.

## 6. Status

- Implemented: theme system and gallery, compositor layer + Hyprland backend, frame/bar/sidebar, dashboard tabs, widget framework and MVP widgets, visualizer + seasonal mode, game panel, schema-driven settings, launcher/overview/lock, Mango and Niri backends.
- Ongoing: polish, multi-monitor edge cases, installer and packaging.

## 7. License

AGPL-3.0.
