#!/usr/bin/env bash
set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
repo_root="$(cd "${script_dir}/.." && pwd)"

echo "Linux environment detection for platformer-native"
echo

distro_name="unknown"
if [[ -f /etc/os-release ]]; then
    distro_name="$(. /etc/os-release && printf '%s' "${PRETTY_NAME:-${NAME:-unknown}}")"
fi

echo "Distro: ${distro_name}"
echo "XDG_CURRENT_DESKTOP: ${XDG_CURRENT_DESKTOP:-<unset>}"
echo "DESKTOP_SESSION: ${DESKTOP_SESSION:-<unset>}"
echo "XDG_SESSION_TYPE: ${XDG_SESSION_TYPE:-<unset>}"
echo

have_gtk="no"
have_qt="no"
if pkg-config --exists gtk4 || pkg-config --exists gtk+-3.0; then
    have_gtk="yes"
fi
if pkg-config --exists Qt6Core || pkg-config --exists Qt5Core; then
    have_qt="yes"
fi

echo "GTK development packages detected: ${have_gtk}"
echo "Qt development packages detected: ${have_qt}"
echo

echo "Framework choice is based on installed game/tooling support, not on the desktop shell alone."
echo "This starter project prefers SDL2 on Linux because it is practical for windowing, input, and simple 2D rendering."
echo

if pkg-config --exists sdl2; then
    echo "SDL2 development files detected."
    echo "Selected Linux framework: SDL2"
    exit 0
fi

cat <<'EOF'
SDL2 development files were not found via pkg-config.

Install SDL2 development headers and pkg-config/pkgconf, then rerun:
  Fedora: sudo dnf install SDL2-devel pkgconf-pkg-config
  Ubuntu/Debian: sudo apt install libsdl2-dev pkg-config
  Arch: sudo pacman -S sdl2 pkgconf

The Linux implementation intentionally fails here because rendering/input integration depends on SDL2 being installed.
EOF
exit 1
