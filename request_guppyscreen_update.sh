#!/bin/sh

# This client runs as the Klipper user. It can request only the fixed update
# operation handled by the root-owned S58 service; it cannot supply commands.
REQUEST_PREFIX="/tmp/guppyscreen-update-request."
RUN_DIR="/var/run/guppyscreen-update"
UPDATE_SERVICE="/usr/apps/etc/init.d/S58guppyscreen_update_service"
ACTIVE_FILE="$RUN_DIR/active.pid"

if [ ! -x "$UPDATE_SERVICE" ]; then
    echo "ERROR: The root update service is not installed. Run the GuppyScreen installer once through SSH as root."
    exit 1
fi

token="$(date +%s)$$"
case "$token" in
    ''|*[!0-9]*) echo "ERROR: Could not create a valid update request ID."; exit 1 ;;
esac

request_dir="$REQUEST_PREFIX$token"

if [ -f "$ACTIVE_FILE" ]; then
    active_pid="$(cat "$ACTIVE_FILE" 2>/dev/null || true)"
    case "$active_pid" in
        ''|*[!0-9]*) ;;
        *)
            if kill -0 "$active_pid" 2>/dev/null; then
                echo "A GuppyScreen update is already running; no second request was queued."
                exit 0
            fi
            ;;
    esac
fi

if ! mkdir "$request_dir" 2>/dev/null; then
    echo "ERROR: Could not queue the update request."
    exit 1
fi

echo "GuppyScreen update queued (request $token). The command returns immediately so Moonraker remains responsive."
echo "Check progress over SSH with: cat $RUN_DIR/status-$token"
echo "Installer output over SSH: cat $RUN_DIR/log-$token"
exit 0


