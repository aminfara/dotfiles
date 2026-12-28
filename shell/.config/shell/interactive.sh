# Environment for terminals only. Fills in what the system (Omarchy) has not set.

if [[ -z ${EDITOR:-} ]] && command -v nvim >/dev/null; then
  export EDITOR=nvim VISUAL=nvim
fi

if command -v bat >/dev/null; then
  export BAT_THEME="${BAT_THEME:-ansi}" # follow the terminal's colours
  export BAT_PAGER="${BAT_PAGER:-less}"
  export PAGER="${PAGER:-bat --paging=always --style=plain}"
  export MANROFFOPT="${MANROFFOPT:--c}" # no raw escape codes in man pages
  export MANPAGER="${MANPAGER:-sh -c 'col -bx | bat --style=plain --language=man'}"
fi
