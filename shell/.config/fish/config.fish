# fish handles interactive use only. The environment comes from bash
# (~/.bashrc, ~/.config/shell), so do not set PATH or exports here.
# This file runs after every conf.d file, including the ones packages ship.

status is-interactive; or return

set -g fish_greeting

# Some mise packages activate it in fish on their own. Do it only when they have not.
if command -q mise; and not functions -q mise
    mise activate fish | source
end

# mise puts its tools ahead of Omarchy's account wrappers (claude, codex).
# Omarchy corrects that order in bash; do the same here.
if set -q OMARCHY_PATH
    function _omarchy_wrappers_first --on-variable PATH
        set -l dir ~/.local/state/omarchy/agent-accounts/bin
        test "$PATH[1]" = $dir; and return
        set -gx PATH $dir (string match -v -- $dir $PATH)
    end
    _omarchy_wrappers_first
end

# VS Code only injects its integration into the bash that started us.
if test "$TERM_PROGRAM" = vscode; and command -q code
    source (code --locate-shell-integration-path fish)
end

# First terminal on this machine: install the plugins. Tried only once, so being
# offline never slows down later terminals. Updates stay manual.
set -l tried ~/.local/state/shell/fish-plugins-tried
if not functions -q fisher; and not test -e $tried; and isatty stdin
    mkdir -p (path dirname $tried); and touch $tried
    echo "First run: installing fish plugins..."
    if install-fish-plugins >/dev/null
        echo "Fish plugins installed."
    else
        echo "Could not install the fish plugins. Run install-fish-plugins to try again."
    end
end
