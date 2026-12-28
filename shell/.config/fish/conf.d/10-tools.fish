# Per-tool setup. Missing tools are skipped. mise is in config.fish.

status is-interactive; or return

command -q starship; and starship init fish | source

# --cmd cd breaks fish's syntax highlighting; 50-abbr.fish aliases cd instead.
command -q zoxide; and zoxide init fish | source

# The fzf.fish plugin has its own bindings. Use fzf's when it is not installed.
if command -q fzf; and not functions -q fzf_configure_bindings
    fzf --fish 2>/dev/null | source
end
