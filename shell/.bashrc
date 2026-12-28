# bash sets up the environment, then hands terminals to fish.
# Keep this file and ~/.config/shell working on bash 3.2, the version macOS ships.

# --- Every bash, scripts and desktop apps included. Must print nothing. ------
[[ -r /usr/share/omarchy/default/bash/env-bootstrap ]] && . /usr/share/omarchy/default/bash/env-bootstrap
[[ -r ~/.config/shell/env.sh ]] && . ~/.config/shell/env.sh

[[ $- != *i* ]] && return

# --- Interactive only. Omarchy goes first, so its defaults win over ours. ----
[[ -n ${OMARCHY_PATH:-} && -r $OMARCHY_PATH/default/bash/envs ]] && . "$OMARCHY_PATH/default/bash/envs"
[[ -r ~/.config/shell/interactive.sh ]] && . ~/.config/shell/interactive.sh

_parent_is_fish() {
  local parent
  if [[ -r /proc/$PPID/comm ]]; then
    read -r parent <"/proc/$PPID/comm"
  else
    parent=$(ps -o comm= -p "$PPID" 2>/dev/null)
  fi
  [[ $parent == *fish ]]
}

# Stay in bash for `bash -ic ...` (VS Code reads the environment that way), dumb
# or missing terminals, `bash` typed in fish, and NO_FISH=1.
if [[ -z ${BASH_EXECUTION_STRING:-} && -z ${NO_FISH:-} && ${TERM:-dumb} != dumb && -t 0 && -t 1 ]] &&
  command -v fish >/dev/null && ! _parent_is_fish; then
  # Not --login: bash has done that work, and a login fish reorders PATH on macOS.
  # TODO: remove this branch once the Claude desktop terminal answers fish's startup
  # query. Until then fish waits 10 seconds in every new tab and prints a warning.
  # https://github.com/anthropics/claude-code/issues/109546
  [[ ${TERM_PROGRAM:-} == claude-desktop ]] && exec fish --features no-query-term
  exec fish
fi
unset -f _parent_is_fish

# --- Still in bash. ----------------------------------------------------------
[[ -n ${OMARCHY_PATH:-} && -r $OMARCHY_PATH/default/bash/rc ]] && . "$OMARCHY_PATH/default/bash/rc"
