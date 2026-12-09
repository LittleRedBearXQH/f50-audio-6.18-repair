run_dir_take() {
    [ "$1" = /run/f50-voice ] && [ "$2" = 0 ] || return 1
    [ ! -L "$1" ] || return 1
    if [ -e "$1" ]; then
        [ -d "$1" ] && [ "$(/opt/mu300/bin/busybox stat -c %u "$1")" = 0 ] && [ "$(/opt/mu300/bin/busybox stat -c %a "$1")" = 700 ] || return 1
    else
        (umask 077; mkdir "$1") || return 1
    fi
}
