# dotfiles

Config files managed with [GNU Stow](https://www.gnu.org/software/stow/). Each top-level folder is a package that mirrors paths relative to the home folder.

## Packages

| Package | Contents |
|---|---|
| `bat` | bat config and theme |
| `flashspace` | FlashSpace settings and profiles |
| `ghostty` | Ghostty config |
| `git` | `.gitconfig` and global ignore file |
| `lazygit` | lazygit config (macOS path) |
| `nvim-minimax` | Neovim config, used through `NVIM_APPNAME=nvim-minimax` |
| `opencode` | opencode config, theme and agents. The LiteLLM key is read from the Keychain item `litellm`, and the proxy `baseURL` goes in `~/.config/opencode/opencode.jsonc` under `providers.litellm.settings` (not in this repo) |
| `starship` | Prompt config |
| `wezterm` | WezTerm config |
| `zellij` | Zellij config, layouts and themes |
| `zsh` | `.zshrc`, `.zshenv`, `.zprofile`, `.profile` |

## Setup on a new Mac

Clone this repo directly into your home folder as `~/dotfiles`, then:

```sh
cd ~/dotfiles
brew bundle install --file=Brewfile

# Create these first. If they are missing, Stow may link a whole parent
# folder into this repo, and other apps would then write files into it.
mkdir -p ~/.config/opencode ~/Library/Application\ Support/lazygit

# Preview, then link
stow -n -v bat flashspace ghostty git lazygit nvim-minimax opencode starship wezterm zellij zsh
stow -v bat flashspace ghostty git lazygit nvim-minimax opencode starship wezterm zellij zsh
```

Stow stops if a real file already exists at a target. Back it up and move it away, then run Stow again.

The Brewfile covers Homebrew packages only. The shell files also expect tools installed in other ways, such as Rust (`~/.cargo`), Vite+ and Flutter.

## Making changes

Edit files either here or through their linked paths, then commit and push from this repo.

`nvim-minimax` was merged from the `nvim-config` repo with `git subtree`, including its history. Changes are now committed here.

## Never commit

Credentials, tokens, private keys or `.gitcookies`. `.gitignore` covers common filenames only, so review `git diff --staged` before committing.
