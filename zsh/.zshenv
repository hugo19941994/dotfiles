# ZSH config for all shells

# Keep PATH entries unique (later prepends move an entry instead of duplicating it)
typeset -U path PATH

# uv, gopass wrapper, Postman CLI
export PATH="$HOME/.local/bin:$PATH"

# Disable Homebrew hints
export HOMEBREW_NO_ENV_HINTS=1

# Editor vars
export VISUAL="nvim"
export EDITOR="nvim"

# Language var
export LANG=en_US.UTF-8

# XDG vars
export XDG_CONFIG_HOME="$HOME/.config"
export XDG_CACHE_HOME="$HOME/.cache"
export XDG_DATA_HOME="$HOME/.local/share"

# ZSH vars
export ZDOTDIR="$XDG_CONFIG_HOME/zsh"
export LESSHISTFILE="$XDG_CACHE_HOME/less/history"
# less (used by git/delta, man, more): keep colours (-R), exit if it fits on one
# screen (-F), scroll with the mouse wheel. Hold Shift to select text while in less.
export LESS="-R -F --mouse --wheel-lines=3"

# Go vars
export GOPATH="$HOME/.go"
export PATH="$PATH:$GOPATH/bin"
