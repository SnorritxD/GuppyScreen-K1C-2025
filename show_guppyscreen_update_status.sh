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
    echo "GuppyScreen update request $token: queued; waiting for the root service."
elif [ "$(cat "$status_file" 2>/dev/null)" = "running" ]; then
    echo "GuppyScreen update request $token: running. Recent output:"
elif [ "$(cat "$status_file" 2>/dev/null)" = "0" ]; then
    echo "GuppyScreen update request $token: completed successfully. Recent output:"
else
    result="$(cat "$status_file" 2>/dev/null || true)"
    echo "GuppyScreen update request $token: finished with exit code $result. Recent output:"
fi

if [ -r "$log_file" ]; then
    tail -n 30 "$log_file"
else
    found=0
    for partial_log in "$RUN_DIR/log-$token.tmp."*; do
        [ -r "$partial_log" ] || continue
        tail -n 30 "$partial_log"
        found=1
    done
    [ "$found" = "1" ] || echo "No installer output yet. Run UPDATE_GUPPYSCREEN_STATUS again in a few seconds."
fi

exit 0

