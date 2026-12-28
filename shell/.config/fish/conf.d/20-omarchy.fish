# Omarchy's bash helpers, run in bash so they follow Omarchy's updates.
# Left out: names used in 50-abbr.fish (c, ga, gd, ...), and helpers that change
# the current directory, which a child bash cannot do for us.

status is-interactive; and set -q OMARCHY_PATH; or return

for name in \
    a cx cy ca h t ic ix icx mup \
    tdl tds tdlm tsl hdl hds hdlm hsl \
    compress decompress ff eff sff \
    fip dip lip rsw lsw dsw iso2sd format-drive
    function $name --inherit-variable name --description "Omarchy: $name"
        # "$name" is the command and its arguments follow as $1, $2, ...
        bash -ic "$name \"\$@\"" $name $argv
    end
end
