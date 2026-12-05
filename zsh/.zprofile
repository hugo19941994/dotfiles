# ZSH config for login shells

# Added by OrbStack: command-line tools and integration
source ~/.orbstack/shell/init.zsh 2>/dev/null || :

# Load brew
eval $(/opt/homebrew/bin/brew shellenv)


# brew shellenv prepends /opt/homebrew/bin, so put ~/.local/bin back in front
# (the gopass Keychain wrapper there must win over Homebrew's gopass)
path=("$HOME/.local/bin" $path)
