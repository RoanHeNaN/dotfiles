#!/usr/bin/env bash
# Install an official CMake or Ninja release without replacing unrelated files.
_install_build_tool() (
    set -o pipefail
    local tool="$1" version="$2" url="$3" answer tmp root cmd
    local dest="$HOME/tools/$tool"
    local commands=("$tool")
    if [[ "$tool" == cmake ]]; then
        commands+=(ctest cpack)
    fi
    mkdir -p "$HOME/tools" "$HOME/bin" || return 1
    for cmd in "${commands[@]}"; do
        if [[ -e "$HOME/bin/$cmd" || -L "$HOME/bin/$cmd" ]]; then
            if [[ "$(readlink "$HOME/bin/$cmd")" != "$dest/bin/$cmd" ]]; then
                warn "Existing $HOME/bin/$cmd left untouched."
                return 1
            fi
        fi
    done

    if [[ -x "$dest/bin/$tool" ]]; then
        info "Using existing $dest/bin/$tool"
    elif [[ -e "$dest" || -L "$dest" ]]; then
        warn "Cannot install into existing path: $dest"
        return 1
    else
        read -rp "Install $tool $version to $dest? [Y/n] " answer || return 1
        [[ "${answer:-Y}" =~ ^[Yy]$ ]] || return 0
        tmp="$(mktemp -d "$HOME/tools/.$tool.XXXXXX")" || return 1
        trap 'rm -rf "$tmp"' EXIT
        info "Downloading $url"
        if command -v curl >/dev/null; then
            curl -fsSL --retry 2 "$url" -o "$tmp/archive"
        elif command -v wget >/dev/null; then
            wget -q "$url" -O "$tmp/archive"
        else
            warn "Install curl or wget first."
            return 1
        fi || { warn "$tool download failed."; return 1; }

        root="$tmp/package"
        mkdir "$root" || return 1
        if [[ "$tool" == cmake ]]; then
            tar -xzf "$tmp/archive" --strip-components=1 -C "$root" || return 1
            if [[ -d "$root/CMake.app/Contents" ]]; then
                root="$root/CMake.app/Contents"
            fi
        else
            mkdir "$root/bin" || return 1
            unzip -q "$tmp/archive" ninja -d "$root/bin" || return 1
            chmod +x "$root/bin/ninja" || return 1
        fi
        for cmd in "${commands[@]}"; do
            [[ -x "$root/bin/$cmd" ]] || { warn "Missing $cmd in archive."; return 1; }
        done
        "$root/bin/$tool" --version || return 1
        mv "$root" "$dest" || return 1
    fi
    for cmd in "${commands[@]}"; do
        [[ -L "$HOME/bin/$cmd" ]] || ln -s "$dest/bin/$cmd" "$HOME/bin/$cmd" || return 1
    done
    success "$tool available in $HOME/bin"
)
