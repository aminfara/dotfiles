# dotfiles

Ali's .files

## Installation

```shell
# clone this project
git clone https://github.com/aminfara/dotfiles.git ~/.dotfiles

cd ~/.dotfiles

# install the command line tools (brew, pacman or apt)
shell/.local/bin/install-cli-tools

# link bash and fish; shell/README.md has the macOS and plugin steps
mv ~/.bashrc ~/.bashrc.bak
mv ~/.bash_profile ~/.bash_profile.bak
stow shell

# link ghostty and git into ~/.config
stow ghostty git

# macOS only: the full Brewfile, apps and fonts included
stow homebrew
brew bundle --file ~/.config/homebrew/Brewfile

# macOS only: fast key repeat (run in fish)
setup-macos-keyboard

# optional: the older zsh setup
stow zsh

# link lazygit and tmux
ln -s ~/.dotfiles/lazygit $XDG_CONFIG_HOME/lazygit
ln -s ~/.dotfiles/tmux $XDG_CONFIG_HOME/tmux

# link agent instructions and skills into ~/.agents and ~/.claude
~/.dotfiles/agents/install.sh

# later: update Homebrew and everything in the Brewfile
bruc
```
