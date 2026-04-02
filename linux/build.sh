#!/usr/bin/env bash
set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
repo_root="$(cd "${script_dir}/.." && pwd)"
build_dir="${script_dir}/build"
binary="${build_dir}/platformer_native"

"${script_dir}/detect_linux_ui.sh"

if ! command -v nasm >/dev/null 2>&1; then
    echo "nasm is required but was not found in PATH." >&2
    exit 1
fi

if ! command -v gcc >/dev/null 2>&1; then
    echo "gcc is required but was not found in PATH." >&2
    exit 1
fi

mkdir -p "${build_dir}"

echo "Assembling common/game.asm"
nasm -f elf64 "${repo_root}/common/game.asm" -o "${build_dir}/game.o"

echo "Compiling linux/main_sdl.c"
gcc -std=c11 -Wall -Wextra -Wpedantic -O2 \
    "${repo_root}/linux/main_sdl.c" \
    "${build_dir}/game.o" \
    -o "${binary}" \
    $(pkg-config --cflags --libs sdl2)

echo
echo "Build complete: ${binary}"
