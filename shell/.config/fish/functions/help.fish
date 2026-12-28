# Render `<command> --help` through bat. Usage: help git   help git commit
# Falls back to the man page for commands without --help (BSD ls, cp, man).
function help --description 'Render --help output through bat'
    if test (count $argv) -eq 0
        echo "Usage: help <command> [subcommand...]" >&2
        return 1
    end

    set -l out ($argv --help 2>&1)
    if test $status -ne 0
        man -w $argv[1] &>/dev/null; and man $argv[1]; and return
        printf '%s\n' $out
        return 1
    end

    if command -q bat
        printf '%s\n' $out | bat --language=help --style=plain --paging=never
    else
        printf '%s\n' $out
    end
end
