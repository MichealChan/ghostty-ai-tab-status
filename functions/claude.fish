function claude
    functions -q __ai_tab_status_running
    or source "$__fish_config_dir/functions/__ai_tab_status.fish"

    set -l proxy (__ai_tab_status_proxy)
    if test -x "$proxy"
        set -l claude_bin (command -s claude)
        command "$proxy" -- "$claude_bin" $argv
        return $status
    end

    command claude $argv
end
