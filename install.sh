#!/usr/bin/env bash
# StylishShell installer: copy or link the shell into ~/.config/quickshell/StylishShell.
# No sudo. Your compositor config is not modified; the autostart snippet is printed.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEST="${XDG_CONFIG_HOME:-$HOME/.config}/quickshell/StylishShell"
BIN="${XDG_BIN_HOME:-$HOME/.local/bin}"
MODE="copy"
ASSUME=0
DRY=0

usage() {
    cat <<EOF
Usage: ./install.sh [--copy|--link] [--yes] [--dry-run] [--uninstall]

  --copy        copy src/ and bin/ to $DEST (default)
  --link        symlink $DEST to this checkout (updates with git pull)
  --yes         do not ask for confirmation
  --dry-run     print actions only
  --uninstall   remove $DEST and the ~/.local/bin launchers (state is kept)
EOF
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        --copy) MODE="copy" ;;
        --link) MODE="link" ;;
        --yes|-y) ASSUME=1 ;;
        --dry-run) DRY=1 ;;
        --uninstall) MODE="uninstall" ;;
        -h|--help) usage; exit 0 ;;
        *) echo "Unknown option: $1" >&2; usage >&2; exit 1 ;;
    esac
    shift
done

run() {
    if [[ "$DRY" == "1" ]]; then
        printf '  + %s\n' "$*"
    else
        "$@"
    fi
}

confirm() {
    [[ "$ASSUME" == "1" ]] && return 0
    local ans=""
    read -rp "$1 [y/N]: " ans || return 1
    [[ "$ans" =~ ^[YyДд]$ ]]
}

uninstall() {
    echo "Removing $DEST and launchers from $BIN"
    confirm "Uninstall StylishShell?" || { echo "Cancelled."; exit 0; }
    for f in stylishshell-session stylishshell-binds stylishshell-setup; do
        [[ -L "$BIN/$f" || -f "$BIN/$f" ]] && run rm -f "$BIN/$f"
    done
    if [[ -L "$DEST" ]]; then
        run rm -f "$DEST"
    elif [[ -d "$DEST" ]]; then
        run rm -rf "$DEST"
    fi
    echo "State is kept: ${XDG_STATE_HOME:-$HOME/.local/state}/stylishshell"
    exit 0
}

[[ "$MODE" == "uninstall" ]] && uninstall

[[ -f "$ROOT/src/shell.qml" ]] || { echo "src/shell.qml not found in $ROOT" >&2; exit 1; }

echo "StylishShell installer"
echo "  source: $ROOT"
echo "  target: $DEST ($MODE)"
echo

if [[ "$MODE" == "copy" && -e "$DEST" && ! -L "$DEST" ]]; then
    BK="$DEST.bak.$(date +%Y%m%d_%H%M%S)"
    echo "Existing install found; backup: $BK"
    run mv "$DEST" "$BK"
fi

if [[ "$MODE" == "link" ]]; then
    run mkdir -p "$(dirname "$DEST")"
    run ln -sfn "$ROOT" "$DEST"
else
    run mkdir -p "$DEST"
    run cp -a "$ROOT/src" "$ROOT/bin" "$DEST/"
    [[ -d "$ROOT/docs" ]] && run cp -a "$ROOT/docs" "$DEST/docs"
fi

run mkdir -p "$BIN"
for f in stylishshell-session stylishshell-binds stylishshell-setup; do
    run ln -sf "$DEST/bin/$f" "$BIN/$f"
done

echo
echo "Installed. Launchers: $BIN/stylishshell-*"
echo
echo "Add autostart to Hyprland (Lua config, e.g. ~/.config/hypr/custom/execs.lua):"
cat <<'EOF'
hl.on("hyprland.start", function()
    hl.exec_cmd("$HOME/.local/bin/stylishshell-session")
end)
EOF
echo
echo "Then: hyprctl reload && ~/.local/bin/stylishshell-session"
echo "Optional deps: matugen, cava, awww, playerctl, wpctl, brightnessctl, cliphist, grim, slurp, wf-recorder."
