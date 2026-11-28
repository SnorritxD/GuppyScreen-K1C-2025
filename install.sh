#!/bin/sh

set -e

REPO="https://github.com/SnorritxD/GuppyScreen-K1C-2025.git"
DIR="/usr/data/GuppyScreen-K1C-2025"

echo "=================================="
echo "GuppyScreen K1C 2025 Installer"
echo "=================================="

if ! command -v git >/dev/null 2>&1; then
    echo "ERROR: git is required"
    exit 1
fi

repair_tracked_mode()
{
    file="$1"
    record="$(git ls-files --stage -- "$file" 2>/dev/null || true)"
    [ -n "$record" ] || return 0

    index_mode="$(printf '%s\n' "$record" | awk 'NR == 1 { print $1 }')"
    index_blob="$(printf '%s\n' "$record" | awk 'NR == 1 { print $2 }')"
    working_blob="$(git hash-object "$file" 2>/dev/null || true)"

    # Only repair a mode-only change. Never overwrite locally edited contents.
    [ -n "$index_blob" ] && [ "$index_blob" = "$working_blob" ] || return 0
    case "$index_mode" in
        100644) chmod 644 "$file" ;;
        100755) chmod 755 "$file" ;;
    esac
}

if [ -d "$DIR/.git" ]; then
    echo "Updating repository..."
    cd "$DIR"
    repair_tracked_mode installer/install.sh
    repair_tracked_mode uninstall.sh
    git pull
else
    echo "Cloning repository..."
    cd /usr/data

    if [ -e "$DIR" ]; then
        echo "ERROR: $DIR already exists but is not a git repository."
        echo "Remove it manually or move it before installing."
        exit 1
    fi

    git clone "$REPO" "$DIR"
fi

cd "$DIR"

chmod +x installer/install.sh
chmod +x uninstall.sh

./installer/install.sh
