#!/bin/sh

# This client runs as the Klipper user. It can request only the fixed update
# operation handled by the root-owned S58 service; it cannot supply commands.
REQUEST_PREFIX="/tmp/guppyscreen-update-request."
RUN_DIR="/var/run/guppyscreen-update"
WAIT_SECONDS=600
UPDATE_SERVICE="/usr/apps/etc/init.d/S58guppyscreen_update_service"

if [ ! -x "$UPDATE_SERVICE" ]; then
    echo "ERROR: The root update service is not installed. Run the GuppyScreen installer once through SSH as root."
    exit 1
fi

token="$(date +%s)$$"
case "$token" in
    ''|*[!0-9]*) echo "ERROR: Could not create a valid update request ID."; exit 1 ;;
esac

request_dir="$REQUEST_PREFIX$token"
status_file="$RUN_DIR/status-$token"
log_file="$RUN_DIR/log-$token"

if ! mkdir "$request_dir" 2>/dev/null; then
    echo "ERROR: Could not queue the update request."
    exit 1
fi

echo "GuppyScreen update requested; waiting for the root update service..."
while [ "$WAIT_SECONDS" -gt 0 ]; do
    if [ -f "$status_file" ]; then
        result="$(cat "$status_file" 2>/dev/null || true)"
        case "$result" in
            running) ;;
            ''|*[!0-9]*) ;;
            *)
                [ ! -f "$log_file" ] || cat "$log_file"
                exit "$result"
                ;;
        esac
    fi
    sleep 1
    WAIT_SECONDS=$((WAIT_SECONDS - 1))
done

echo "ERROR: Timed out waiting for the root update service. Check that the S58 update service is running; if it is not installed, run the GuppyScreen installer once over SSH as root."
exit 1

