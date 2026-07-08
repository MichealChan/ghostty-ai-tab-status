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

function __ai_tab_status_set_title
    set -l marker $argv[1]
    set -l project (__ai_tab_status_project)

    __ai_tab_status_enabled
    or return 0

    printf '\033]0;%s %s\007' "$marker" "$project"
end

function __ai_tab_status_running
    __ai_tab_status_set_title "◌"
end

function __ai_tab_status_done
    __ai_tab_status_set_title "●"
end
