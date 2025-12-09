#!/usr/bin/env bash
set -euo pipefail

# Usage: sudo ./copy_to_htdocs.sh [--apply]
# By default the script runs in dry-run mode and prints actions.
# Pass --apply to actually perform the copy and permission changes.

SRC="/home/elomscansio/Downloads/joinmebig.com"
DEST_PARENT="/opt/lampp/htdocs"
DEST="$DEST_PARENT/$(basename "$SRC")"
TIMESTAMP="$(date +%Y%m%d_%H%M%S)"
DRY_RUN=true
if [ "${1:-}" = "--apply" ]; then
  DRY_RUN=false
fi

if [ ! -d "$SRC" ]; then
  echo "Source not found: $SRC"
  exit 1
fi

if [ "$EUID" -ne 0 ]; then
  echo "Please run this script with sudo (it needs root to write to $DEST_PARENT)."
  exit 1
fi

echo "SRC: $SRC"
echo "DEST: $DEST"
echo "Mode: $( $DRY_RUN && echo "DRY-RUN" || echo "APPLY" )"

# detect webserver user (prefer daemon or www-data)
WWW_USER=""
# look for common processes
for p in apache2 httpd httpd.bin; do
  pid=$(pgrep -u 1 -f "$p" | head -n1 || true)
  if [ -n "$pid" ]; then
    WWW_USER=$(ps -o user= -p "$pid" | awk '{print $1}')
    break
  fi
done
# fallback checks
if [ -z "$WWW_USER" ]; then
  if id daemon >/dev/null 2>&1; then WWW_USER="daemon"; fi
fi
if [ -z "$WWW_USER" ]; then
  if id www-data >/dev/null 2>&1; then WWW_USER="www-data"; fi
fi
if [ -z "$WWW_USER" ]; then
  WWW_USER="daemon"
fi

echo "Detected webserver user: $WWW_USER"

# Step A: backup existing target if exists
if [ -e "$DEST" ]; then
  BACKUP="${DEST}.bak.${TIMESTAMP}"
  echo "Target exists. Will move $DEST -> $BACKUP"
  if [ "$DRY_RUN" = false ]; then
    mv "$DEST" "$BACKUP"
  fi
else
  echo "No existing target at $DEST"
fi

# Step B: rsync copy
RSYNC_CMD=(rsync -a --info=progress2 --delete "$SRC" "$DEST_PARENT/")
echo "Rsync command:"
printf ' %q' "${RSYNC_CMD[@]}"
echo

if [ "$DRY_RUN" = false ]; then
  "${RSYNC_CMD[@]}"
else
  echo "(dry-run) not executing rsync. Re-run with --apply to copy files."
fi

# Step C: set ownership
CHOWN_CMD=(chown -R "$WWW_USER":"$WWW_USER" "$DEST")
echo "Will run: ${CHOWN_CMD[*]}"
if [ "$DRY_RUN" = false ]; then
  "${CHOWN_CMD[@]}"
fi

# Step D: set permissions (directories 755, files 644)
echo "Will set directories to 755 and files to 644 under $DEST"
if [ "$DRY_RUN" = false ]; then
  find "$DEST" -type d -exec chmod 755 {} \;
  find "$DEST" -type f -exec chmod 644 {} \;
fi

# Step E: make common writable dirs (adjust to your app needs)
WRITABLE_DIRS=(
  "$DEST/uploads"
  "$DEST/application/logs"
  "$DEST/application/cache"
  "$DEST/uploads/file"
)
echo "Will set writable permissions (775) for common writable dirs if they exist:"
for d in "${WRITABLE_DIRS[@]}"; do
  echo " - $d"
  if [ "$DRY_RUN" = false ] && [ -d "$d" ]; then
    chmod -R 775 "$d"
    chown -R "$WWW_USER":"$WWW_USER" "$d"
  fi
done

# Step F: restart lampp if available
if [ -x /opt/lampp/lampp ]; then
  echo "Will restart XAMPP/LAMPP to ensure changes take effect."
  if [ "$DRY_RUN" = false ]; then
    /opt/lampp/lampp restart
  fi
else
  echo "/opt/lampp/lampp not found or not executable — skipping restart."
fi

echo "Done. If dry-run, re-run with --apply to perform actions."