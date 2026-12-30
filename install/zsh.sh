#!/usr/bin/env bash
# Install interactive Zsh enhancements for an existing Zsh installation.
set -euo pipefail

install_zsh() (
    local arch target tmp name version url rc backup
    local base="$HOME/tools/zsh"
    rc="${ZDOTDIR:-$HOME}/.zshrc"
    for name in zsh curl tar; do
        command -v "$name" >/dev/null || { warn "Missing dependency: $name"; return 1; }
    done
    case "$(uname -m)" in
        arm64|aarch64) arch=aarch64 ;;
        x86_64|amd64) arch=x86_64 ;;
        *) warn "Unsupported architecture: $(uname -m)"; return 1 ;;
    esac
    case "$(uname -s)" in
        Darwin) target="$arch-apple-darwin" ;;
        Linux) target="$arch-unknown-linux-musl" ;;
        *) warn "Unsupported OS: $(uname -s)"; return 1 ;;
    esac
    mkdir -p "$base" || return 1
    tmp="$(mktemp -d "$base/.install.XXXXXX")" || return 1
    trap 'rm -rf "$tmp"' EXIT
    if [[ ! -x "$base/starship" ]]; then
        info "Downloading Starship for $target"
        url="https://github.com/starship/starship/releases/latest/download/starship-$target.tar.gz"
        curl -fsSL --retry 2 "$url" -o "$tmp/starship.tar.gz" || return 1
        tar -xzf "$tmp/starship.tar.gz" -C "$tmp" starship || return 1
        "$tmp/starship" --version || return 1
        mv "$tmp/starship" "$base/starship" || return 1
    fi
    for name in zsh-autosuggestions zsh-syntax-highlighting; do
        [[ -f "$base/$name/$name.zsh" ]] && continue
        [[ ! -e "$base/$name" ]] || { warn "Incomplete install: $base/$name"; return 1; }
        case "$name" in
            zsh-autosuggestions) version=v0.7.1 ;;
            zsh-syntax-highlighting) version=0.8.0 ;;
        esac
        info "Downloading $name $version"
        url="https://codeload.github.com/zsh-users/$name/tar.gz/refs/tags/$version"
        curl -fsSL --retry 2 "$url" -o "$tmp/$name.tar.gz" || return 1
        mkdir "$tmp/$name" || return 1
        tar -xzf "$tmp/$name.tar.gz" --strip-components=1 -C "$tmp/$name" || return 1
        [[ -f "$tmp/$name/$name.zsh" ]] || return 1
        mv "$tmp/$name" "$base/$name" || return 1
    done
    if ! grep -qF '# >>> dotfiles interactive zsh >>>' "$rc" 2>/dev/null; then
        if [[ -f "$rc" ]]; then
            backup="$rc.bak.$(date +%Y%m%d%H%M%S)"
            cp -p "$rc" "$backup" || return 1
            info "Backed up $rc to $backup"
        fi
        cat >> "$rc" <<'ZSHRC' || return 1

# >>> dotfiles interactive zsh >>>
export DOTFILES_DIR="${DOTFILES_DIR:-$HOME/code/dotfiles}"
if [[ -o interactive && -r "$DOTFILES_DIR/zsh/init.zsh" ]]; then
    source "$DOTFILES_DIR/zsh/init.zsh"
fi
# <<< dotfiles interactive zsh <<<
ZSHRC
    fi
    success "Zsh configured. Open a new terminal or run exec /bin/zsh -l on macOS."
)

if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
    source "$(dirname "$0")/_common.sh"
    install_zsh
fi
