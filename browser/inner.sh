#!/bin/sh
# Prototype only. Entered in fresh mount/PID namespaces; never patches Kindle root.
set -eu
: "${BASE:?Browser directory required}"
MNT=/var/tmp/yomigami-browser-root
MODE=${2:-headless}
mount --make-rprivate /
mkdir -p "$MNT"
LOOP=${1:?An allocated probe loop device is required}
case "$LOOP" in /dev/loop/[0-9]*) ;; *) exit 1;; esac
mount -o noatime "$LOOP" "$MNT"
# Remove upstream's explicit sandbox bypass, inside the optional image only.
if grep -q -- '--no-sandbox' "$MNT/etc/chromium/kbrowser.conf"; then
 sed -i 's/--no-sandbox --test-type//' "$MNT/etc/chromium/kbrowser.conf"
fi
if grep -q -- '--no-sandbox' "$MNT/etc/chromium/kbrowser.conf"; then exit 1; fi
# Never replace a matching policy on every launch.
policy='{"BrowserSignin":0,"SyncDisabled":true,"MetricsReportingEnabled":false,"BackgroundModeEnabled":false}'
policy_file="$MNT/etc/chromium/policies/managed/kbrowser.json"
[ "$(cat "$policy_file" 2>/dev/null || true)" = "$policy" ] || printf '%s\n' "$policy" > "$policy_file"
mount -t proc proc "$MNT/proc"
mount -t tmpfs -o size=96m,mode=1777 tmpfs "$MNT/tmp"
mount -t tmpfs -o size=2m,mode=755 tmpfs "$MNT/dev"
for n in null zero random urandom; do touch "$MNT/dev/$n"; mount --bind "/dev/$n" "$MNT/dev/$n"; done
mkdir -p "$MNT/dev/shm" "$MNT/run" "$MNT/.oldroot"
mount -t tmpfs -o size=192m,mode=1777 tmpfs "$MNT/dev/shm"
mount -t tmpfs -o size=8m,mode=755 tmpfs "$MNT/run"
cp /etc/resolv.conf "$MNT/etc/resolv.conf"
cp "$BASE/request" "$MNT/tmp/yomigami-address"
chmod 644 "$MNT/tmp/yomigami-address"
if [ "$MODE" = visual ]; then
 kit="$MNT/opt/kbrowser/touchkit/kit.js"
 # Build once, then reuse the verified keyboard and toolbar across launches.
 stamp="$MNT/opt/kbrowser/.yomigami-ui"
 signature=$(sha256sum "$BASE/touch_controls.sh" "$BASE/performance.sh" "$BASE/overlay_layer.js" "$BASE/inner.sh" | sha256sum)
 if [ ! -s "$stamp" ] || [ "$(cat "$stamp")" != "$signature" ] || ! grep -q YOMIGAMI_UI_V3 "$kit"; then
   cp "$kit" "$kit.next"
   sh "$BASE/touch_controls.sh" "$kit.next"
   grep -q YOMIGAMI_UI_V3 "$kit.next"
   mv "$kit.next" "$kit"
   printf '%s\n' "$signature" > "$stamp"
 fi
 mkdir -p "$MNT/tmp/.X11-unix"
 mount --bind /tmp/.X11-unix "$MNT/tmp/.X11-unix"
 cp "$BASE/visual_session.sh" "$MNT/tmp/yomigami-visual-test"
fi
cd "$MNT"
pivot_root . .oldroot
umount -l /.oldroot
if [ "$MODE" = visual ]; then exec /bin/sh /tmp/yomigami-visual-test; fi
exec /bin/su -s /bin/sh kindle -c 'export HOME=/home/kindle XDG_RUNTIME_DIR=/tmp/yomigami-runtime; mkdir -p "$XDG_RUNTIME_DIR"; chmod 700 "$XDG_RUNTIME_DIR"; echo NAMESPACE_CHECK; unshare -Ur id; echo CHROMIUM_VERSION; chromium --version; echo SANDBOX_TEST; timeout 35 chromium --headless --disable-extensions --disable-background-networking --no-first-run --user-data-dir=/home/kindle/.yomigami-probe --dump-dom about:blank'
