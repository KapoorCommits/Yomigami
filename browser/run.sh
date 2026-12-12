#!/bin/sh
# Experimental, offline, on-device probe. No Kindle Home or reader modifications.
set -eu
BASE="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd -P)"
export BASE
IMAGE="$(cat "$BASE/engine.path")"
case "$IMAGE" in /*) ;; *) echo "Invalid engine path";exit 1;; esac
LOCK=/var/tmp/yomigami-browser-probe.lock
LOOP=''
[ -f "$IMAGE" ] && [ -f "$BASE/inner.sh" ] || { echo 'Missing staged probe files'; exit 1; }
[ "$(id -u)" = 0 ] || { echo 'Device setup requires root'; exit 1; }
mkdir "$LOCK" || { echo 'Another browser probe is running'; exit 1; }
cleanup() {
    if [ -n "$LOOP" ]; then
        number=${LOOP##*/}
        backing=$(cat "/sys/block/loop$number/loop/backing_file" 2>/dev/null || true)
        if [ "$backing" = "$IMAGE" ]; then losetup -d "$LOOP" || echo 'Could not detach probe loop device'; fi
    fi
    rmdir "$LOCK" 2>/dev/null || true
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM HUP
# This Kindle exposes /dev/loop/0, not the /dev/loop0 path assumed by mount -o loop.
# losetup itself atomically rejects an occupied device; never detach to make room.
for device in /dev/loop/*; do
    [ -b "$device" ] || continue
    if losetup "$device" >/dev/null 2>&1; then continue; fi
    if losetup "$device" "$IMAGE"; then LOOP=$device;break;fi
 done
[ -n "$LOOP" ] || { echo 'No free loop device'; exit 1; }
MODE=visual
ADDRESS=${1:-https://example.com}
case "$ADDRESS" in https://*|http://*) ;; *) echo "Invalid browser address";exit 1;; esac
printf "%s\n" "$ADDRESS" > "$BASE/request"
chmod 600 "$BASE/request"
case "$MODE" in headless|visual) ;; *) echo "Unknown test mode";exit 1;; esac
printf 'Browser start: %s\n' "$(date)"
grep -E 'MemAvailable|SwapFree' /proc/meminfo || true
STATUS=0
unshare -m -p -f sh "$BASE/inner.sh" "$LOOP" "$MODE" || STATUS=$?
printf 'Browser exit: %s status=%s\n' "$(date)" "$STATUS"
grep -E 'MemAvailable|SwapFree' /proc/meminfo || true
rm -f "$BASE/request"
exit "$STATUS"
