#!/usr/bin/env bash
# Check that bash and fish start the way shell/README.md says.
# Stows the package into a throwaway $HOME, so your own files are not touched.
# Needs bash, fish, stow and tmux. Works on bash 3.2, the version macOS ships.
set -uo pipefail

repo="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
bash_bin="${TEST_BASH:-/bin/bash}"
work="$(mktemp -d "${TMPDIR:-/tmp}/shell-startup.XXXXXX")"
home="$work/home"
socket="shell-startup-$$"
cleanup() {
  clean tmux -L "$socket" kill-server 2>/dev/null
  sleep 1 # let the shells finish writing their history
  rm -rf "$work"
}
trap cleanup EXIT
failures=0

for tool in fish stow tmux; do
  command -v "$tool" >/dev/null || { echo "shell-startup: needs $tool" >&2; exit 2; }
done

# Run with a minimal environment, as a fresh login would. PATH holds only the
# directories the tools above live in, plus the system ones.
base_path="$(dirname "$(command -v fish)"):$(dirname "$(command -v tmux)"):/usr/local/bin:/usr/bin:/bin"
clean() {
  env -i HOME="$home" USER="${USER:-test}" SHELL="$bash_bin" TERM=xterm-256color LANG="${LANG:-C.UTF-8}" PATH="$base_path" "$@"
}

check() { # <name> <expected pattern> <actual>
  # shellcheck disable=SC2053 # the pattern is meant to glob
  if [[ $3 == $2 ]]; then
    echo "ok    $1"
  else
    echo "FAIL  $1"
    echo "      expected: $2"
    echo "      actual:   $3"
    failures=$((failures + 1))
  fi
}

# Type lines into a new terminal and print what the last one wrote to $out.
# Each line runs in whichever shell has the prompt, so use syntax both accept.
pane() { # <session> <line>...
  local session="$1" out="$work/$1.out" line i
  shift
  clean tmux -L "$socket" -f /dev/null new-session -d -s "$session" -x 150 -y 40 -c "$home"
  sleep 1.5
  for line in "$@"; do
    clean tmux -L "$socket" send-keys -t "$session" -l "${line//OUT/$out}"
    clean tmux -L "$socket" send-keys -t "$session" Enter
    sleep 1
  done
  for ((i = 0; i < 50; i++)); do
    [[ -s $out ]] && break
    sleep 0.1
  done
  tr '\n' ' ' <"$out" 2>/dev/null
}

mkdir -p "$home"
stow --dir="$repo" --target="$home" --no-folding shell || exit 1
echo 'export FROM_BASH=yes' >"$home/.config/shell/local.sh"

# fish builds completions from man pages in the background unless this exists,
# and would still be writing them during cleanup.
mkdir -p "$home/.cache/fish/generated_completions" "$home/.local/share/fish/generated_completions"

# Keep the plugin download out of every check except its own.
tried="$home/.local/state/shell/fish-plugins-tried"
mkdir -p "$(dirname "$tried")" && touch "$tried"

# --- bash keeps scripts and desktop apps -------------------------------------
report='echo "bash=${BASH_VERSION:+yes} env=${FROM_BASH:-no}"'
check "bash -lc stays in bash, with the environment" "bash=yes env=yes" "$(clean "$bash_bin" -lc "$report" 2>&1)"
check "bash -ilc (VS Code) stays in bash, with the environment" "*bash=yes env=yes" "$(clean "$bash_bin" -ilc "$report" 2>/dev/null </dev/null)"
check "a non-interactive login prints nothing" "" "$(clean "$bash_bin" -lc : 2>&1)"
check '~/.local/bin is on PATH' "*:$home/.local/bin:*" ":$(clean "$bash_bin" -lc 'echo "$PATH"'):"
check "mise shims are on PATH" "*:$home/.local/share/mise/shims:*" ":$(clean "$bash_bin" -lc 'echo "$PATH"'):"
check "loading twice does not change PATH" "same" \
  "$(clean "$bash_bin" -lc 'a=$PATH; . ~/.bashrc; [[ $a == "$PATH" ]] && echo same || echo "$a -> $PATH"')"
check "a virtualenv stays ahead of our directories" "*/venv/bin:*$home/.local/share/mise/shims:*" "$(clean PATH="/venv/bin:$base_path" "$bash_bin" -c '. ~/.config/shell/env.sh; echo "$PATH"')"

# --- terminals get fish ------------------------------------------------------
fish_report='echo "fish=$FISH_VERSION env=$FROM_BASH shell=$SHELL" > OUT'
bash_report='echo "bash=$BASH_VERSION" > OUT'
pane terminal "$fish_report" >"$work/1" &
pane bash_in_fish bash "$bash_report" >"$work/2" &
pane opt_out 'env NO_FISH=1 sh -c "exec $SHELL"' "$bash_report" >"$work/3" &
pane nested 'sh -c "$SHELL; true"' "$fish_report" >"$work/4" &
pane claude 'env TERM_PROGRAM=claude-desktop sh -c "$SHELL; true"' 'status test-feature query-term; echo "query-term=$status" > OUT' >"$work/8" &
pane fish_errors 'fish -ic true > OUT 2>&1; echo done >> OUT' >"$work/5" &
wait
check "a terminal gets fish, the bash environment and SHELL=bash" "fish=[0-9]* env=yes shell=$bash_bin " "$(cat "$work/1")"
check "typing bash in fish stays in bash" "bash=[0-9]* " "$(cat "$work/2")"
check "NO_FISH=1 stays in bash" "bash=[0-9]* " "$(cat "$work/3")"
check "a shell opened by another program gets fish" "fish=[0-9]* *" "$(cat "$work/4")"
check "the Claude desktop terminal gets fish without terminal queries" "query-term=1 " "$(cat "$work/8")"
check "fish starts without errors" "done " "$(cat "$work/5")"

# --- first run without a network ---------------------------------------------
# The marker is removed inside the terminal, so that terminal does not install.
pane offline "rm $tried; env https_proxy=http://127.0.0.1:9 fish -ic 'echo opened' > OUT 2>&1" >"$work/7"
check "an offline first run still opens fish" "First run: *Could not install the fish plugins.*opened " "$(cat "$work/7")"
check "the plugin install is not tried again" "yes" "$([[ -e $tried ]] && echo yes)"

# --- Omarchy -----------------------------------------------------------------
if [[ -r /usr/share/omarchy/default/bash/rc ]]; then
  mkdir -p "$home/.local/state/omarchy/agent-accounts/bin"
  pane omarchy 'functions -q tdl; and echo helpers > OUT.tmp' 'echo $PATH[1] >> OUT.tmp; echo $EDITOR >> OUT.tmp; compress .config; test -s .config.tar.gz; and echo ran >> OUT.tmp; mv OUT.tmp OUT' >"$work/6"
  check "Omarchy helpers, wrapper order and editor reach fish" "helpers $home/.local/state/omarchy/agent-accounts/bin omarchy-launch-editor --inline ran " "$(cat "$work/6")"
fi

echo
if ((failures)); then
  echo "$failures failed"
  exit 1
fi
echo "All passed ($("$bash_bin" --version | head -1))"
