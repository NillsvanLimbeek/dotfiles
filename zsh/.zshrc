# plugins
plugins=(git fzf-tab zsh-syntax-highlighting)

# Path to your oh-my-zsh installation.
export ZSH="/Users/nillsvanlimbeek/.oh-my-zsh"
source $ZSH/oh-my-zsh.sh

export PATH="/Users/nillsvanlimbeek/.local/bin/:$PATH"

# nvim
alias vim=nvim
export NVIM_APPNAME=nvim-minimax

# starship
eval "$(starship init zsh)" 

# eza -> better ls
# alias ls="eza --color=always --long --git --no-filesize --icons=always --no-time --no-user --no-permissions"
alias ls="eza --color=always --long --git --icons=always --header"

# fzf
eval "$(fzf --zsh)"

# zsh autocomplete
source $(brew --prefix)/share/zsh-autosuggestions/zsh-autosuggestions.zsh

# Change directory aliases
alias home='cd ~'
alias cd..='cd ..'
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias .....='cd ../../../..'

# Search command line history
alias h="history | grep "

# bun completions
[ -s "/Users/nillsvanlimbeek/.bun/_bun" ] && source "/Users/nillsvanlimbeek/.bun/_bun"

# bun
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"
export PATH="/opt/homebrew/lib/ruby/gems/4.0.0/bin:$PATH"
export PATH="/opt/homebrew/opt/ruby/bin:$PATH"

# Added by Antigravity
export PATH="/Users/nillsvanlimbeek/.antigravity/antigravity/bin:$PATH"

export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion

# Android
export ANDROID_HOME=$HOME/Library/Android/sdk
export PATH=$PATH:$ANDROID_HOME/emulator
export PATH=$PATH:$ANDROID_HOME/platform-tools
export JAVA_HOME=/Applications/Android\ Studio.app/Contents/jbr/Contents/Home


# Herd injected PHP 8.4 configuration.
export HERD_PHP_84_INI_SCAN_DIR="/Users/nillsvanlimbeek/Library/Application Support/Herd/config/php/84/"


# Herd injected PHP binary.
export PATH="/Users/nillsvanlimbeek/Library/Application Support/Herd/bin/":$PATH

# Added by LM Studio CLI (lms)
export PATH="$PATH:/Users/nillsvanlimbeek/.lmstudio/bin"
# End of LM Studio CLI section


# Vite+ bin (https://viteplus.dev)
. "$HOME/.config/vite-plus/env"

# LiteLLM key for opencode, read from the macOS Keychain
export LITELLM_API_KEY="$(security find-generic-password -s litellm -w 2>/dev/null)"

# Keep zoxide at the end of this file
# zoxide -> better cd
eval "$(zoxide init zsh)"
# Not inside Claude Code: its shell snapshot copies aliases/functions but not
# zoxide's chpwd hook, so `z` prints a config warning there and a fuzzy `cd`
# can silently jump to the wrong directory.
[[ -z $CLAUDECODE ]] && alias cd="z"
# zoxide's Space-Tab completion runs an interactive fzf inside the completion
# system, which hangs under fzf-tab (it captures completion output, so fzf has no tty).
# Use plain directory completion instead; fzf-tab already gives you fuzzy selection.
compdef _cd z

# zellij: name the tab after the AI tool in use, reset to the dir name on exit
_zj_tab_run() {
  local name=$1; shift
  if [[ -n $ZELLIJ ]]; then
    zellij action rename-tab "$name"
    command "$@"
    local rc=$?
    zellij action rename-tab "${PWD:t}"
    return $rc
  else
    command "$@"
  fi
}
claude()   { _zj_tab_run "Claude" claude "$@"; }
opencode() { _zj_tab_run "OpenCode" opencode "$@"; }
