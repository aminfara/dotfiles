# Login shells. Everything lives in .bashrc so every kind of bash gets the same setup.

# macOS: hide "The default interactive shell is now zsh".
export BASH_SILENCE_DEPRECATION_WARNING=1

[[ -r ~/.bashrc ]] && . ~/.bashrc
