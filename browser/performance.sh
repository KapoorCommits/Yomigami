#!/bin/sh
set -eu
FILE=${1:?Touch Kit path required}
if grep -q YOMIGAMI_KEYBOARD_CACHE_V1 "$FILE"; then exit 0; fi
awk '
/  function renderKeyboard\(\) \{/ {
 print "  // YOMIGAMI_KEYBOARD_CACHE_V1: reuse keys until the layout actually changes."
 print "  let keyboardSignature = null;"
 print
 print "    const signature = JSON.stringify([sym, shift, layoutIdx, cfg.layouts]);"
 print "    if (signature === keyboardSignature && $(\"#kb\").childElementCount) return;"
 print "    keyboardSignature = signature;"
 next
}
{print}
' "$FILE" > "$FILE.yomigami-tmp"
cat "$FILE.yomigami-tmp" > "$FILE"
rm -f "$FILE.yomigami-tmp"
