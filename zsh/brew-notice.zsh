# Homebrew update notice
# Runs `brew outdated` in the background and exports BREW_OUTDATED with the
# count, which the starship prompt shows (see [env_var.BREW_OUTDATED]).
# Checks once at shell startup and again after brew upgrade/install/etc.

# Start a background check; _brew_notice_done runs when it finishes.
_brew_notice_check() {
  local fd
  exec {fd}< <(brew outdated --quiet 2>/dev/null | wc -l)
  zle -F -w $fd _brew_notice_done
}

# Widget: read the count, update the variable, redraw the prompt in place.
_brew_notice_done() {
  local fd=$1 count
  read -r count <&$fd
  zle -F $fd         # stop watching the file descriptor
  exec {fd}<&-       # close it
  if (( count > 0 )); then
    export BREW_OUTDATED=$count
  else
    unset BREW_OUTDATED
  fi
  zle reset-prompt
}
zle -N _brew_notice_done

# Before a command: flag a re-check if it changes installed packages.
_brew_notice_preexec() {
  [[ $1 == *brew\ (upgrade|install|reinstall|uninstall|remove|rm)* ]] && _brew_notice_pending=1
}

# Before the next prompt: run the flagged re-check.
_brew_notice_precmd() {
  (( _brew_notice_pending )) || return
  _brew_notice_pending=0
  _brew_notice_check
}

autoload -Uz add-zsh-hook
add-zsh-hook preexec _brew_notice_preexec
add-zsh-hook precmd _brew_notice_precmd

_brew_notice_check
