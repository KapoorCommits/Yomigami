#!/bin/sh
# Prototype overlay for the optional Touch Kit. No Kindle firmware changes.
set -eu
FILE=${1:?Touch Kit JavaScript path required}
[ -s "$FILE" ] || exit 1
if ! grep -q 'case "quit":' "$FILE"; then
 sed 's/case "back": history.back(); break;/case "quit": send({ cmd: "quit" }); break; case "back": history.back(); break;/' "$FILE" > "$FILE.yomigami-tmp"
 cat "$FILE.yomigami-tmp" > "$FILE"
fi
sed 's/data-a="back" title="Back">\&#9664;/data-a="back" class="wide" title="Previous web page">Back/; s/data-a="fs" title="Full screen">\&#10530;/data-a="quit" class="wide" title="Return to Kindle">Exit/' "$FILE" > "$FILE.yomigami-tmp"
cat "$FILE.yomigami-tmp" > "$FILE"
rm -f "$FILE.yomigami-tmp"
# Replace our appended overlay so existing installations receive revisions.
awk '/^\/\/ YOMIGAMI_TOP_LAYER_V[0-9]+:/ {exit} {print}' "$FILE" > "$FILE.yomigami-tmp"
cat "$FILE.yomigami-tmp" > "$FILE"
rm -f "$FILE.yomigami-tmp"
sh "$(dirname "$0")/performance.sh" "$FILE"
if ! grep -q YOMIGAMI_UI_V3 "$FILE"; then
 awk '
 /adoptCss\(root, KIT_CSS\);/ {
   print
   print "  // YOMIGAMI_UI_V3"
   print "  adoptCss(root, `"
   print "    #bar { gap:5px; padding:6px; border-top:1px solid #777 }"
   print "    #bar button { border-radius:11px; border:1px solid #888; min-width:0; padding:0 2px }"
   print "    #bar button.wide { font-size:15px; font-weight:600 }"
   print "    #bar [data-a=url] { background:#111; color:white }"
   print "    .row button { border-radius:9px; border:1px solid #888; font-size:21px }"
   print "    .row button.fn:not(.on):not(:active) { background:#eee }"
   print "    button:active { transform:scale(.96); background:#111; color:white }"
   print "    #url input { border-radius:12px; padding:0 14px }"
   print "  `);"
   next
 }
 {print}' "$FILE" > "$FILE.yomigami-tmp"
 sed 's/Return to Kindle/Return to Yomigami/g; s/Quit browser (back to Kindle)/Return to Yomigami/g; s/title="Tabs">\&#9638;/class="wide" title="Tabs">Tabs/; s/title="Keyboard">\&#9000;/class="wide" title="Keyboard">Keys/' "$FILE.yomigami-tmp" > "$FILE"
 rm -f "$FILE.yomigami-tmp"
fi
cat "$(dirname "$0")/overlay_layer.js" >> "$FILE"
