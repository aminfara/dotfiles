# Fast key repeat, and key repeat instead of the accent picker in VS Code.
function setup-macos-keyboard --description 'Set fast key repeat on macOS'
    if test (uname) != Darwin
        echo "setup-macos-keyboard: macOS only" >&2
        return 1
    end
    defaults write NSGlobalDomain KeyRepeat -int 2
    defaults write NSGlobalDomain InitialKeyRepeat -int 15
    defaults write com.microsoft.VSCode ApplePressAndHoldEnabled -bool false
end
