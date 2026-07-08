function fish_title
    functions -q __ai_tab_status_fish_title
    or source "$__fish_config_dir/functions/__ai_tab_status.fish"

    set -l ai_title (__ai_tab_status_fish_title)
    if test $status -eq 0
        echo $ai_title
        return 0
    end

    set -l ssh
    set -q SSH_TTY
    and set ssh "["(prompt_hostname | string sub -l 10 | string collect)"]"

    if set -q argv[1]
        echo -- $ssh (string sub -l 20 -- $argv[1]) (prompt_pwd -d 1 -D 1)
    else
        set -l command (status current-command)
        if test "$command" = fish
            set command
        end
        echo -- $ssh (string sub -l 20 -- $command) (prompt_pwd -d 1 -D 1)
    end
end
