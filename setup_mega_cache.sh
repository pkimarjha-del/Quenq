#!/bin/sh
set -eu

APP_DATA_DIR="/var/palm/data/com.custom.quenq"
MEGA_ROOT="/tmp/mega_storage"
TARGET="${MEGA_ROOT}/tv_cache/quenq"

echo "Close Quenq on the TV before continuing; this moves its app data and replaces it with a symlink."

if [ "$(id -u)" -ne 0 ]; then
  echo "Run this script as root on the TV." >&2
  exit 1
fi

if [ ! -d "$MEGA_ROOT" ] || [ ! -w "$MEGA_ROOT" ]; then
  echo "MEGA storage is not available and writable at $MEGA_ROOT; refusing to use local /tmp storage." >&2
  exit 1
fi
if command -v mountpoint >/dev/null 2>&1; then
  if ! mountpoint -q "$MEGA_ROOT"; then
    echo "$MEGA_ROOT is not a mount point; refusing to use local /tmp storage." >&2
    exit 1
  fi
elif ! awk -v path="$MEGA_ROOT" '$2 == path { found = 1 } END { exit !found }' /proc/mounts; then
  echo "Cannot confirm that $MEGA_ROOT is mounted; refusing to use local /tmp storage." >&2
  exit 1
fi

if [ -L "$APP_DATA_DIR" ]; then
  current_target=$(readlink "$APP_DATA_DIR")
  if [ "$current_target" = "$TARGET" ]; then
    echo "Quenq data already points to $TARGET."
    exit 0
  fi
  echo "$APP_DATA_DIR is already a symlink to $current_target; refusing to replace it." >&2
  exit 1
fi

if [ ! -d "$APP_DATA_DIR" ]; then
  echo "Quenq data directory not found at $APP_DATA_DIR; no files were changed." >&2
  exit 1
fi

mkdir -p "$TARGET"
if [ ! -w "$TARGET" ]; then
  echo "Target is not writable: $TARGET" >&2
  exit 1
fi

BACKUP="${APP_DATA_DIR}.pre-mega.$(date +%Y%m%d%H%M%S)"
if [ -e "$BACKUP" ]; then
  echo "Backup path already exists: $BACKUP" >&2
  exit 1
fi

cp -a "$APP_DATA_DIR/." "$TARGET/"
mv "$APP_DATA_DIR" "$BACKUP"
if ! ln -s "$TARGET" "$APP_DATA_DIR"; then
  mv "$BACKUP" "$APP_DATA_DIR"
  echo "Could not create symlink; restored the original data directory." >&2
  exit 1
fi

echo "Quenq data now points to $TARGET."
echo "Original data was preserved at $BACKUP."
echo "Close Quenq before running this script. /tmp is usually volatile; verify the MEGA mount is persistent and available at boot."
