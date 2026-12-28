# Environment for every bash; fish and desktop apps inherit it. Must print nothing.

export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
export XDG_DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
export XDG_CACHE_HOME="${XDG_CACHE_HOME:-$HOME/.cache}"
export XDG_STATE_HOME="${XDG_STATE_HOME:-$HOME/.local/state}"

# Homebrew (Apple silicon, Intel, Linux), where it is installed.
for _brew in /opt/homebrew/bin/brew /usr/local/bin/brew /home/linuxbrew/.linuxbrew/bin/brew; do
  [[ -x $_brew ]] || continue
  [[ -n ${HOMEBREW_PREFIX:-} ]] || eval "$("$_brew" shellenv bash)"
  # shellenv prints nothing when brew already leads PATH.
  export HOMEBREW_PREFIX="${HOMEBREW_PREFIX:-${_brew%/bin/brew}}"
  break
done
unset _brew

# Put our directories just ahead of the system ones. Whatever a parent process
# put first (a virtualenv, mise's active tools, Omarchy's wrappers) stays first.
_place_on_path() {
  local ours="$1" rest="$PATH:" result="" placed="" entry
  while [[ -n $rest ]]; do
    entry=${rest%%:*}
    rest=${rest#*:}
    [[ -z $entry || ":$ours:" == *":$entry:"* ]] && continue
    case $entry in
      /usr/local/sbin | /usr/local/bin | /usr/sbin | /usr/bin | /sbin | /bin)
        [[ -z $placed ]] && result+="$ours:" && placed=1
        ;;
    esac
    result+="$entry:"
  done
  [[ -z $placed ]] && result+="$ours:"
  export PATH="${result%:}"
}
# mise shims give scripts and desktop apps the right tool versions.
_place_on_path "$XDG_DATA_HOME/mise/shims:$HOME/.local/bin${HOMEBREW_PREFIX:+:$HOMEBREW_PREFIX/bin:$HOMEBREW_PREFIX/sbin}"
unset -f _place_on_path

# systemd's user ssh-agent, unless the session already provides an agent.
if [[ -z ${SSH_AUTH_SOCK:-} && -S ${XDG_RUNTIME_DIR:-}/ssh-agent.socket ]]; then
  export SSH_AUTH_SOCK="$XDG_RUNTIME_DIR/ssh-agent.socket"
fi

# Machine-specific settings, not tracked in git.
[[ -r ~/.config/shell/local.sh ]] && . ~/.config/shell/local.sh
:
