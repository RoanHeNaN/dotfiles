#!/usr/bin/env bash
set -euo pipefail

install_ninja() {
    local version="${NINJA_VERSION:-1.13.2}" platform
    case "$(uname -s)-$(uname -m)" in
        Darwin-arm64|Darwin-x86_64) platform=mac ;;
        Linux-x86_64) platform=linux ;;
        Linux-aarch64|Linux-arm64) platform=linux-aarch64 ;;
        *) warn "Unsupported Ninja platform: $(uname -sm)"; return 1 ;;
    esac
    source "$(dirname "${BASH_SOURCE[0]}")/_build_tool.sh" || return 1
    _install_build_tool ninja "$version" "https://github.com/ninja-build/ninja/releases/download/v$version/ninja-$platform.zip"
}

if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
    source "$(dirname "$0")/_common.sh"
    install_ninja
    ensure_bashrc
    hint_source_bashrc
fi
