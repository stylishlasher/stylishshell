# StylishShell

🇷🇺 Русский · 🇬🇧 [English](README.en.md)

**SIGNAL** — приборная панель для Hyprland на Quickshell: строгий Material You из обоев (matugen), геометрия glyph-rice (плотные поверхности, влитые в края панели, dot-matrix) и атмосфера Serpantinum (аккуратные edge-anchored панели, новогодний слой).

> Проект в активной разработке: фазы 0–9 реализованы, идёт полировка UI/UX.

## Возможности

- **Бар, Frame и Pulse line.** Настраиваемый бар (сторона, full / compact island, порядок модулей), периметральная рамка (толщина, внутреннее скругление), пульсирующая линия по краю от общего `cava`-потока.
- **Сайдбар.** Уведомления с группировкой и действиями, быстрые переключатели (Wi‑Fi, Bluetooth, DND, Новый год, Game Mode, тема/обои), громкость/яркость, компактный медиаблок.
- **Дашборд.** Вкладки Overview / Media / Performance / Weather: dot-matrix часы, погода open-meteo, календарь, плеер с визуализатором, CPU/GPU/RAM/диск/сеть и графики.
- **Виджеты.** Реестр виджетов с манифестами и режимом редактирования на рабочем столе (drag, resize, сетка, сохранение).
- **Игровая панель** (`Super+Shift+G`): прицел, микшер приложений PipeWire, HUD ресурсов, запись/реплей, заметки, закреплённая картинка, Game Mode с восстановлением состояния композитора.
- **Настройки.** Схема-ориентированные разделы с автогенерацией UI, поиском, живым предпросмотром, импортом/экспортом и hot-reload.
- **Лаунчер, обзор, локскрин, пауэр-меню, cheat sheet, F-клавиши, clipboard/emoji.**
- **Визуализатор** на общем `cava`-потоке и **новогодний режим**, полностью выключаемый в простое.
- **Мультикомпозитор:** слой `Compositor` с бэкендами Hyprland, MangoWC (`mmsg`) и Niri (`niri msg --json`).

## Требования

- Arch Linux или производный (пакеты ниже — из `extra`/AUR).
- Quickshell ≥ 0.3.2 (Qt 6.12), Hyprland ≥ 0.57 (Lua-конфиг).
- Базовое: `quickshell`, `hyprland`, `pipewire`/`wireplumber`, `xdg-desktop-portal-hyprland`, `matugen`, `cava`, `awww`, `playerctl`, `brightnessctl`, `wl-clipboard`, `cliphist`, `grim`, `slurp`, `wf-recorder`, `jq`, `python`, `imagemagick`, `ffmpeg`, `kitty`, `noto-fonts`, `ttf-jetbrains-mono-nerd`.
- Опционально: `gpu-screen-recorder` (запись), `networkmanager`, `bluez`, `upower`.

## Установка

```bash
git clone https://github.com/stylishlasher/stylishshell.git
cd stylishshell
./install.sh --link      # или --copy
```

Добавь автозапуск в Hyprland (Lua, например `~/.config/hypr/custom/execs.lua`):

```lua
hl.on("hyprland.start", function()
    hl.exec_cmd("$HOME/.local/bin/stylishshell-session")
end)
```

Затем:

```bash
hyprctl reload
~/.local/bin/stylishshell-session
```

`install.sh --uninstall` убирает шелл и лаунчеры, состояние в `~/.local/state/stylishshell` остаётся.

## Бинды по умолчанию

| Комбинация | Действие |
|---|---|
| `Super+R`, `Alt+Space` | Лаунчер |
| `Super+A` | Сайдбар |
| `Super+0` | Обзор |
| `Super+U` | Настройки |
| `Super+W` | Обои |
| `Super+L` | Локскрин |
| `Super+Shift+G` | Игровая панель |
| `Super+Escape` | Пауэр-меню |
| `Super+Period` | Эмодзи |
| `Super+V` | Буфер обмена |
| `Super+/` | Cheat sheet |
| `F1`–`F12` | F-клавиши |

## Структура

```
src/        QML-шелл (components, panels, widgets, services, theme, compositor)
bin/        stylishshell-session, stylishshell-binds, stylishshell-setup
docs/       DESIGN.md — архитектура и решения
install.sh  установка/удаление
```

## Благодарности

Вдохновение и геометрия: [glyph-rice](https://github.com/Nebelung-cloud/glyph-rice) (Nebelung-cloud), [serpantinum](https://github.com/ilyamiro/serpantinum) (ilyamiro), [end-4/dots-hyprland](https://github.com/end-4/dots-hyprland) (end-4), [quickshell](https://quickshell.org).

## Лицензия

AGPL-3.0. См. [LICENSE](LICENSE).
