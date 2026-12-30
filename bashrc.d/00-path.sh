# bashrc.d/00-path.sh - PATH configuration
# Sourced by ~/.bashrc via dotfiles

# Dotfiles bin directory
[[ -d "$HOME/bin" ]] && export PATH="$HOME/bin:$PATH"
[[ -d "$HOME/code/dotfiles/bin" ]] && export PATH="$HOME/code/dotfiles/bin:$PATH"

# ldb_toolchain (legacy flat layout, then versioned current/ — current wins)
[[ -d "$HOME/tools/ldb_toolchain/bin" ]] && export PATH="$HOME/tools/ldb_toolchain/bin:$PATH"
[[ -d "$HOME/tools/ldb_toolchain/current/bin" ]] && export PATH="$HOME/tools/ldb_toolchain/current/bin:$PATH"

# anaconda (conda-standalone)
[[ -d "$HOME/tools/anaconda/bin" ]] && export PATH="$HOME/tools/anaconda/bin:$PATH"

# rclone
[[ -d "$HOME/tools/rclone/bin" ]] && export PATH="$HOME/tools/rclone/bin:$PATH"

# GitHub CLI
[[ -d "$HOME/tools/github-cli/bin" ]] && export PATH="$HOME/tools/github-cli/bin:$PATH"

# Git (user-space install)
[[ -d "$HOME/tools/git/bin" ]] && export PATH="$HOME/tools/git/bin:$PATH"

# Maven
[[ -d "$HOME/tools/maven/bin" ]] && export PATH="$HOME/tools/maven/bin:$PATH"

# ripgrep
[[ -d "$HOME/tools/ripgrep/bin" ]] && export PATH="$HOME/tools/ripgrep/bin:$PATH"

# Go
[[ -d "$HOME/tools/go/bin" ]] && export PATH="$HOME/tools/go/bin:$PATH"
[[ -d "$HOME/go/bin" ]] && export PATH="$HOME/go/bin:$PATH"

# Monitoring tools
[[ -d "$HOME/tools/monitoring/prometheus" ]] && export PATH="$HOME/tools/monitoring/prometheus:$PATH"
[[ -d "$HOME/tools/monitoring/grafana/bin" ]] && export PATH="$HOME/tools/monitoring/grafana/bin:$PATH"
[[ -d "$HOME/tools/monitoring/node_exporter" ]] && export PATH="$HOME/tools/monitoring/node_exporter:$PATH"

# Java - prefer JAVA_HOME if set
if [[ -n "${JAVA_HOME:-}" && -d "$JAVA_HOME/bin" ]]; then
    export PATH="$JAVA_HOME/bin:$PATH"
fi

# Local bin (pip, etc.)
[[ -d "$HOME/.local/bin" ]] && export PATH="$HOME/.local/bin:$PATH"

# Zsh has a native unique array tied to PATH.
if [[ -n "${ZSH_VERSION:-}" ]]; then
    typeset -gU path PATH
    return 0
fi

# Deduplicate PATH entries while preserving order
_dedupe_path() {
    # macOS ships Bash 3.2, which lacks associative arrays.
    local dir result=""
    local -a dirs
    IFS=: read -r -a dirs <<< "$PATH"
    for dir in "${dirs[@]}"; do
        [[ -z "$dir" || ":$result:" == *":$dir:"* ]] && continue
        result="${result:+$result:}$dir"
    done
    export PATH="$result"
}
_dedupe_path
unset -f _dedupe_path
