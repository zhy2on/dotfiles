#!/bin/sh
# Pane sync with a per-window master switch, for tmux.conf's y, e and w.
#
#   sync.sh toggle <window_id>   y: turn the window's sync on or off
#   sync.sh pane on <pane_id>    w: this pane joins the window's sync
#   sync.sh pane off <pane_id>   e: this pane leaves it
#
# A pane joins unless e took it out. While the window's sync is on, only the panes that join
# are synchronized; while it is off, none are. Each pane's synchronize-panes is set here, so a
# pane never follows the window's own synchronize-panes.

set -e

apply() { # <pane_id> <window master: on|off>
    if [ "$2" = on ] && [ "$(tmux show -pqv -t "$1" @sync-member)" != off ]; then
        tmux set -p -t "$1" synchronize-panes on
    else
        tmux set -p -t "$1" synchronize-panes off
    fi
}

case "$1" in
toggle)
    w=$2
    if [ "$(tmux show -wqv -t "$w" @sync-master)" = on ]; then m=off; else m=on; fi
    tmux set -wq -t "$w" @sync-master "$m"
    for p in $(tmux list-panes -t "$w" -F '#{pane_id}'); do apply "$p" "$m"; done
    tmux display-message "sync $m"
    ;;
pane)
    p=$3
    tmux set -pq -t "$p" @sync-member "$2"
    m=$(tmux show -wqv -t "$(tmux display -p -t "$p" '#{window_id}')" @sync-master)
    apply "$p" "${m:-off}"
    tmux display-message "pane sync $2 (window sync ${m:-off})"
    ;;
*)
    echo "usage: $0 toggle <window_id> | pane on|off <pane_id>" >&2
    exit 1
    ;;
esac
