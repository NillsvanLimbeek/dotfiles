# plugins
plugins=(git fzf-tab zsh-syntax-highlighting)

# Path to your oh-my-zsh installation.
export ZSH="/Users/nillsvanlimbeek/.oh-my-zsh"
source $ZSH/oh-my-zsh.sh

export PATH="/Users/nillsvanlimbeek/.local/bin/:$PATH"

# nvim
alias vim=nvim

# starship
eval "$(starship init zsh)" 

# eza -> better ls
alias ls="eza --color=always --long --git --no-filesize --icons=always --no-time --no-user --no-permissions"

# zoxide -> better cd
eval "$(zoxide init zsh)"
alias cd="z"

# fzf
eval "$(fzf --zsh)"

# zsh autocomplete
source $(brew --prefix)/share/zsh-autosuggestions/zsh-autosuggestions.zsh
