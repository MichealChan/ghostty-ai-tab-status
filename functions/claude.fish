function claude
    functions -q __ai_tab_status_running
    or source "$__fish_config_dir/functions/__ai_tab_status.fish"

    __ai_tab_status_running
    command claude $argv
    set -l wrapped_status $status
    __ai_tab_status_done
    return $wrapped_status
end
