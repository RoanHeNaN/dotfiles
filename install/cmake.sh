#!/usr/bin/env bash
set -euo pipefail

install_cmake() {
    local version="${CMAKE_VERSION:-4.5.2}" platform
    case "$(uname -s)-$(uname -m)" in
        Darwin-arm64|Darwin-x86_64) platform=macos-universal ;;
        Linux-x86_64) platform=linux-x86_64 ;;
        Linux-aarch64|Linux-arm64) platform=linux-aarch64 ;;
        *) warn "Unsupported CMake platform: $(uname -sm)"; return 1 ;;
    esac
    source "$(dirname "${BASH_SOURCE[0]}")/_build_tool.sh" || return 1
    _install_build_tool cmake "$version" "https://github.com/Kitware/CMake/releases/download/v$version/cmake-$version-$platform.tar.gz"
}

if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
    source "$(dirname "$0")/_common.sh"
    install_cmake
    ensure_bashrc
    hint_source_bashrc
fi
