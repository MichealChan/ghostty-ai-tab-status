function codex
    functions -q __ai_tab_status_running
    or source "$__fish_config_dir/functions/__ai_tab_status.fish"

    set -l proxy (__ai_tab_status_proxy)
    if test -x "$proxy"
        set -l codex_bin (command -s codex)
        command "$proxy" -- "$codex_bin" $argv
        return $status
    end

    command codex $argv
end
