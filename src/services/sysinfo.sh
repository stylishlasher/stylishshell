#!/usr/bin/env bash

export LC_ALL=C
export LC_NUMERIC=C

. /etc/os-release 2>/dev/null

echo "os=${PRETTY_NAME:-Linux}"
echo "kernel=$(uname -r)"
echo "uptime=$(uptime -p 2>/dev/null | sed 's/^up //')"
echo "packages=$(pacman -Qq 2>/dev/null | wc -l)"
echo "shell=$(basename "${SHELL:-sh}")"
echo "wm=${XDG_CURRENT_DESKTOP:-Hyprland}"
echo "cpu=$(lscpu 2>/dev/null | sed -n 's/^Model name: *//p' | head -1)"
echo "gpu=$(lspci 2>/dev/null | sed -n 's/.*VGA compatible controller: //p' | head -1)"
echo "memory=$(free -h 2>/dev/null | awk '/^Mem:/{print $3" / "$2}')"
echo "disk=$(df -h / 2>/dev/null | awk 'NR==2{print $3" / "$2}')"
echo "terminal=${TERM:-kitty}"
