# ZSH config for interactive shells

setopt auto_cd # automatically cd into directories when typing their name

# Quote URLs automatically when pasting
autoload -Uz bracketed-paste-magic url-quote-magic
zle -N bracketed-paste bracketed-paste-magic
zle -N self-insert url-quote-magic

# Load antidote for plugin management
# HOMEBREW_PREFIX comes from `brew shellenv` (.zprofile); faster than running `brew --prefix`
source ${HOMEBREW_PREFIX:-/opt/homebrew}/opt/antidote/share/antidote/antidote.zsh
antidote load

# Custom aliases
alias cat='bat --style=plain --paging=never'
alias ls='eza -la --icons --git'
alias htop='btop'
alias top='btop'
alias rm="rm -i"
alias vi="nvim"
alias vim="nvim"
alias openvpn="/Applications/OpenVPN\ Connect/OpenVPN\ Connect.app/contents/MacOS/OpenVPN\ Connect"
alias du="dust"
alias df="duf"

# Load fzf completion
# ctrl-t to search for files and directories
# ctrl-r to search command history
# alt-c to search for directories and cd into them (option+c on macOS)
source <(fzf --zsh)

# Load direnv
eval "$(direnv hook zsh)"

# Load starship prompt
eval "$(starship init zsh)"

# Synced history across multiple computers
eval "$(atuin init zsh)"
HISTSIZE=10000     # in-memory, for !!, !$, fc, etc.
SAVEHIST=0         # write nothing to ~/.zsh_history
setopt hist_ignore_space # ignore commands that start with a space
setopt hist_ignore_all_dups # ignore duplicates

# smarter cd
eval "$(zoxide init zsh --cmd cd)"

# Homebrew update notice (background check)
source ~/.config/dotfiles/zsh/brew-notice.zsh

# Add dotfiles bin directory to PATH
export PATH="$HOME/.config/dotfiles/bin:$PATH"
