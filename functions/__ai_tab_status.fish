function __ai_tab_status_enabled
    if test "$AI_TAB_STATUS_DISABLE" = "1"
        return 1
    end

    if test "$AI_TAB_STATUS_FORCE" = "1"
        return 0
    end

    if set -q GHOSTTY_RESOURCES_DIR; or set -q GHOSTTY_BIN_DIR
        return 0
    end

    string match -qi "*ghostty*" -- "$TERM_PROGRAM"
end

function __ai_tab_status_project
    if test -n "$AI_TAB_STATUS_PROJECT"
        echo "$AI_TAB_STATUS_PROJECT"
        return 0
    end

    basename "$PWD"
end

function __ai_tab_status_proxy
    if test -n "$AI_TAB_STATUS_PROXY"
        echo "$AI_TAB_STATUS_PROXY"
        return 0
    end

    echo "$HOME/.local/bin/ai-tab-status"
end

function __ai_tab_status_title
    set -l marker $argv[1]
    set -l project (__ai_tab_status_project)

    echo "$marker $project"
end

function __ai_tab_status_running_marker
    if test -n "$AI_TAB_STATUS_RUNNING_MARKER"
        echo "$AI_TAB_STATUS_RUNNING_MARKER"
    else
        echo "🔴"
    end
end

function __ai_tab_status_done_marker
    if test -n "$AI_TAB_STATUS_DONE_MARKER"
        echo "$AI_TAB_STATUS_DONE_MARKER"
    else
        echo "🟢"
    end
end

function __ai_tab_status_set_title
    set -l marker $argv[1]

    __ai_tab_status_enabled
    or return 0

    printf '\033]0;%s\007' (__ai_tab_status_title "$marker")
end

function __ai_tab_status_start_heartbeat
    set -l marker $argv[1]

    __ai_tab_status_enabled
    or return 0

    __ai_tab_status_stop_heartbeat

    set -l token (mktemp -t ai-tab-status.XXXXXX)
    set -l title (__ai_tab_status_title "$marker")
    set -g __ai_tab_status_heartbeat_token "$token"

    command fish -c 'while test -e "$argv[1]"; printf "\033]0;%s\007" "$argv[2]"; sleep 0.5; end' "$token" "$title" &
    set -g __ai_tab_status_heartbeat_pid $last_pid
end

function __ai_tab_status_stop_heartbeat
    if set -q __ai_tab_status_heartbeat_token
        rm -f "$__ai_tab_status_heartbeat_token"
        set -e __ai_tab_status_heartbeat_token
    end

    if set -q __ai_tab_status_heartbeat_pid
        wait "$__ai_tab_status_heartbeat_pid" 2>/dev/null
        set -e __ai_tab_status_heartbeat_pid
    end
end

function __ai_tab_status_running
    set -g __ai_tab_status_state running
    set -l marker (__ai_tab_status_running_marker)
    __ai_tab_status_set_title "$marker"
    __ai_tab_status_start_heartbeat "$marker"
end

function __ai_tab_status_done
    __ai_tab_status_stop_heartbeat
    set -g __ai_tab_status_state done
    __ai_tab_status_set_title (__ai_tab_status_done_marker)
end

function __ai_tab_status_fish_title
    switch "$__ai_tab_status_state"
        case running
            __ai_tab_status_title (__ai_tab_status_running_marker)
        case done
            __ai_tab_status_title (__ai_tab_status_done_marker)
        case '*'
            return 1
    end
end
