#!/usr/bin/env bash
set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
build_dir="${script_dir}/build"
binary="${build_dir}/platformer_native"

"${script_dir}/build.sh"

if [[ ! -x "${binary}" ]]; then
    echo "Expected binary was not produced: ${binary}" >&2
    exit 1
fi

exec "${binary}"
