#!/bin/sh

RUN_DIR="/var/run/guppyscreen-update"
LATEST_REQUEST="/tmp/guppyscreen-update-latest"

if [ ! -r "$LATEST_REQUEST" ]; then
    echo "No GuppyScreen update request found."
    exit 1
fi

token="$(cat "$LATEST_REQUEST" 2>/dev/null || true)"
case "$token" in
    ''|*[!0-9]*)
        echo "No valid GuppyScreen update request ID found."
        exit 1
        ;;
esac

status_file="$RUN_DIR/status-$token"
log_file="$RUN_DIR/log-$token"

if [ ! -f "$status_file" ]; then
    state="queued; waiting for the root service"
elif [ "$(cat "$status_file" 2>/dev/null)" = "running" ]; then
    state="running"
elif [ "$(cat "$status_file" 2>/dev/null)" = "0" ]; then
    state="completed successfully"
else
    result="$(cat "$status_file" 2>/dev/null || true)"
    state="failed with exit code $result"
fi

if [ "${1:-}" = "--follow" ]; then
    last_state_file="/tmp/guppyscreen-update-last-state"
    last_state="$(cat "$last_state_file" 2>/dev/null || true)"
    if [ "$state" != "$last_state" ]; then
        echo "GuppyScreen update $token: $state."
        printf '%s\n' "$state" > "$last_state_file"
    fi

    if [ -r "$log_file" ]; then
        selected_log="$log_file"
    else
        selected_log=""
        for partial_log in "$RUN_DIR/log-$token.tmp."*; do
            if [ -r "$partial_log" ]; then
                selected_log="$partial_log"
                break
            fi
        done
    fi

    if [ -n "$selected_log" ]; then
        offset_file="/tmp/guppyscreen-update-log-offset"
        offset="$(cat "$offset_file" 2>/dev/null || echo 0)"
        case "$offset" in ''|*[!0-9]*) offset=0 ;; esac
        size="$(wc -c < "$selected_log" 2>/dev/null | tr -d '[:space:]' || echo 0)"
        case "$size" in ''|*[!0-9]*) size=0 ;; esac
        [ "$size" -ge "$offset" ] || offset=0
        if [ "$size" -gt "$offset" ]; then
            start=$((offset + 1))
            tail -c "+$start" "$selected_log"
            printf '%s\n' "$size" > "$offset_file"
        fi
    fi
else
    echo "GuppyScreen update $token: $state. Recent output:"
    if [ -r "$log_file" ]; then
        tail -n 30 "$log_file"
    else
        found=0
        for partial_log in "$RUN_DIR/log-$token.tmp."*; do
            [ -r "$partial_log" ] || continue
            tail -n 30 "$partial_log"
            found=1
        done
        [ "$found" = "1" ] || echo "No installer output yet."
    fi
fi

exit 0


