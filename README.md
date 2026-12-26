# dotfiles

Ali's .files

## Installation

```shell
# clone this project
git clone https://github.com/aminfara/dotfiles.git ~/.dotfiles

# link zsh (~/.zshenv, ~/.config/zsh), the Brewfile, ghostty and git into ~/.config
[[ -f ~/.zshenv ]] && mv -f ~/.zshenv ~/.zshenv.bak
brew install stow
cd ~/.dotfiles && stow zsh homebrew ghostty git

# install the tools listed in the Brewfile
brew bundle --file ~/.config/homebrew/Brewfile

# start a new zsh session
zsh

# macOS only: fast key repeat
setup-macos-keyboard

# link lazygit and tmux
ln -s ~/.dotfiles/lazygit $XDG_CONFIG_HOME/lazygit
ln -s ~/.dotfiles/tmux $XDG_CONFIG_HOME/tmux

# link agent instructions and skills into ~/.agents and ~/.claude
~/.dotfiles/agents/install.sh

# later: update Homebrew and everything in the Brewfile
bruc
```
