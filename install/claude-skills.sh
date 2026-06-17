#!/usr/bin/env bash
# install/claude-skills.sh - Symlink user-level Claude Code skills from the
# dotfiles-managed skills directory into ~/.claude/skills.

if [[ -z "${BASH_VERSION:-}" ]]; then
    exec bash "$0" "$@"
fi

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" && pwd)"
DOTFILES_DIR="${DOTFILES_DIR:-$(cd "$SCRIPT_DIR/.." && pwd)}"
source "$SCRIPT_DIR/_common.sh"

SKILLS_SRC_DIR="$DOTFILES_DIR/claude/skills"
SKILLS_DEST_DIR="$HOME/.claude/skills"

link_skill() {
    local src="$1"
    local name dest
    name="$(basename "$src")"
    dest="$SKILLS_DEST_DIR/$name"

    if [[ -L "$dest" && "$(readlink "$dest")" == "$src" ]]; then
        success "$dest already linked"
        return 0
    fi

    if [[ -e "$dest" || -L "$dest" ]]; then
        local backup="${dest}.bak.$(date +%Y%m%d%H%M%S)"
        mv "$dest" "$backup"
        warn "Backed up existing $dest -> $backup"
    fi

    ln -s "$src" "$dest"
    success "Linked $dest -> $src"
}

install_claude_skills() {
    echo
    info "=== Claude Code skills setup ==="
    echo

    if [[ ! -d "$SKILLS_SRC_DIR" ]]; then
        warn "No tracked skills directory: $SKILLS_SRC_DIR"
        return 0
    fi

    mkdir -p "$SKILLS_DEST_DIR"

    local found=0
    local skill_dir
    for skill_dir in "$SKILLS_SRC_DIR"/*/; do
        [[ -d "$skill_dir" ]] || continue
        found=1
        link_skill "${skill_dir%/}"
    done

    if [[ "$found" -eq 0 ]]; then
        warn "No skills found under $SKILLS_SRC_DIR"
    fi
}

if [[ "${BASH_SOURCE[0]:-$0}" == "$0" ]]; then
    install_claude_skills
fi
