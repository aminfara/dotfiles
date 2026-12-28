# Install fisher and the plugins in fish_plugins. Run again to update them.
function install-fish-plugins --description 'Install or update fish plugins'
    if not functions -q fisher
        set -l url https://raw.githubusercontent.com/jorgebucaran/fisher/main/functions/fisher.fish
        curl -fsSL $url | source
        functions -q fisher; or begin
            echo "install-fish-plugins: could not download fisher" >&2
            return 1
        end
    end
    fisher update
end
