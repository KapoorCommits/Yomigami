#!/bin/sh
set -eu
export DISPLAY=:1
Xvfb :1 -screen 0 1272x1696x24 -ac -nolisten tcp >/tmp/xvfb.log 2>&1 &
XVFB=$!
KVIEW=''
cleanup() { [ -z "$KVIEW" ] || kill "$KVIEW" 2>/dev/null || true; kill "$XVFB" 2>/dev/null || true; }
trap cleanup EXIT
attempt=0
while [ "$attempt" -lt 100 ]; do
 if xdpyinfo >/dev/null 2>&1; then break; fi
 attempt=$((attempt+1))
 sleep 0.08
done
xdpyinfo >/dev/null 2>&1 || { cat /tmp/xvfb.log; exit 1; }
/usr/local/bin/kview -src :1 -dst :0 -title 'L:A_N:application_ID:org.yomigami.browser_PC:N_WS:true_O:U' -delay 32 &
KVIEW=$!
sleep 0.12
kill -0 "$KVIEW" || { echo "Display bridge failed";exit 1; }
mkdir -p /run/dbus
# Session bus is created by dbus-run-session below; no host bus is exposed.
su -s /bin/sh kindle -c 'export DISPLAY=:1 HOME=/home/kindle XDG_RUNTIME_DIR=/tmp/yomigami-runtime KBROWSER_SCALE=2.0; mkdir -p "$XDG_RUNTIME_DIR"; chmod 700 "$XDG_RUNTIME_DIR"; ADDRESS=$(cat /tmp/yomigami-address); exec dbus-run-session -- chromium --user-data-dir=/home/kindle/.yomigami-visual --disable-background-networking --no-first-run --start-fullscreen "$ADDRESS"'
