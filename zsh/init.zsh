# Interactive Zsh only. Do not register hooks twice when reloading .zshrc.
[[ -o interactive && -z ${_dotfiles_zsh_loaded:-} ]] || return 0
typeset -g _dotfiles_zsh_loaded=1

[[ -z ${JAVA_HOME:-} && -d $HOME/tools/jdk ]] && export JAVA_HOME="$HOME/tools/jdk"
source "$DOTFILES_DIR/bashrc.d/00-path.sh"
source "$DOTFILES_DIR/bashrc.d/30-functions.sh"
source "$DOTFILES_DIR/bashrc.d/10-aliases.sh"
if [[ $OSTYPE == darwin* ]]; then
    # Match Starship's bold cyan directories, purple branches and green prompt.
    export LSCOLORS='GxfxcxdxCxegedabagacad'
    alias ls='ls -G'
    alias ll='ls -alh' la='ls -A' l='ls -CF' lt='ls -alht'
    alias ports='lsof -nP -iTCP -sTCP:LISTEN'
fi

HISTFILE=${HISTFILE:-$HOME/.zsh_history}
(( HISTSIZE < 10000 )) && HISTSIZE=10000
(( SAVEHIST < 10000 )) && SAVEHIST=10000
setopt append_history hist_ignore_dups hist_ignore_space

autoload -Uz compinit
(( $+functions[compdef] )) || compinit -i
_dotfiles_dirs() {
    local root
    case $words[1] in
        c) root=$HOME/code ;;
        w) root=$HOME/workspace ;;
        t) root=$HOME/tools ;;
    esac
    _path_files -W "$root" -/
}
compdef _dotfiles_dirs c w t

typeset -g _dotfiles_plugins="$HOME/tools/zsh"
if [[ -x $_dotfiles_plugins/starship ]]; then
    path=("$_dotfiles_plugins" "${path[@]}")
    if [[ -z ${STARSHIP_CONFIG:-} && ! -f ${XDG_CONFIG_HOME:-$HOME/.config}/starship.toml ]]; then
        export STARSHIP_CONFIG="$DOTFILES_DIR/zsh/starship.toml"
    fi
    eval "$(starship init zsh)"
else
    PROMPT='%F{green}%n@%m%f %F{blue}%~%f %# '
fi

# Highlighting must load after other line editor widgets.
for _plugin in zsh-autosuggestions zsh-syntax-highlighting; do
    [[ -r $_dotfiles_plugins/$_plugin/$_plugin.zsh ]] && source "$_dotfiles_plugins/$_plugin/$_plugin.zsh"
done
unset _plugin
