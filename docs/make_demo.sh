#!/bin/bash
# Regenerates docs/finder-before.png and docs/finder-after.png: the same folder in Finder
# before (icon view, no grouping) and after (list view, grouped by Kind,
# sorted by Name).
# Uses a throwaway demo folder in a hidden directory (the hourly job skips
# hidden directories), so no personal files appear. Restarts Finder twice.
set -euo pipefail
cd "$(dirname "$0")/.."
W=$(mktemp -d "$HOME/.fvdemo.XXXX"); D="$W/Demo"
# Hide sidebar, path bar and preview pane for the capture (no personal sidebar
# items or home path in the image); the user's values are restored on exit.
PREFS=(ShowSidebar ShowPathbar ShowPreviewPane)
OLD=()   # parallel to PREFS (macOS bash 3.2 has no associative arrays)
for k in "${PREFS[@]}"; do OLD+=("$(defaults read com.apple.finder "$k" 2>/dev/null || echo unset)"); done
restore() {
  osascript -e 'tell application "Finder" to quit'; sleep 3
  for i in "${!PREFS[@]}"; do
    k=${PREFS[$i]}; v=${OLD[$i]}
    if [ "$v" = unset ]; then defaults delete com.apple.finder "$k" 2>/dev/null || true
    else defaults write com.apple.finder "$k" -bool "$([ "$v" = 1 ] && echo true || echo false)"; fi
  done
  open -a Finder; rm -rf "$W"
}
trap restore EXIT
mkdir -p "$D"/{Projects,Photos,Archive}
for f in "Quarterly Report.pdf" "Invoice 2026.pdf" notes.txt "Meeting Notes.rtf" README.md \
         beach.jpg family.png screenshot.png main.py app.js style.css backup.zip song.mp3 clip.mov budget.csv; do
  echo x > "$D/$f"
done
i=0; for f in "$D"/*; do i=$((i+1)); touch -t "2026$(printf '%02d' $(( (i*7)%12+1 )))$(printf '%02d' $(( (i*5)%27+1 )))1200" "$f"; done

PY="$HOME/Library/Application Support/finder-view-fix/venv/bin/python"
records() {  # $1 = before|after: write Demo's view record with Finder stopped
  osascript -e 'tell application "Finder" to quit'; sleep 3
  for k in "${PREFS[@]}"; do defaults write com.apple.finder "$k" -bool false; done
  "$PY" - "$W" "$1" <<'PY'
import sys, importlib.util
s = importlib.util.spec_from_file_location("b", "bulk_group_stamp.py"); b = importlib.util.module_from_spec(s); s.loader.exec_module(b)
r = {("Demo", "vSrn"): ("long", 1)}
if sys.argv[2] == "before":
    r[("Demo", "GRP0")] = ("ustr", "None"); r[("Demo", "vstl")] = ("type", b"icnv")
else:
    r[("Demo", "GRP0")] = ("ustr", "Kind"); r[("Demo", "vstl")] = ("type", b"Nlsv")
b.write_records(sys.argv[1] + "/.DS_Store", r)
PY
  open -a Finder; sleep 3
}
shot() {  # $1 = output png
  osascript -e "tell application \"Finder\"
    activate
    set w to make new Finder window to (POSIX file \"$D\" as alias)
    set bounds of w to {80, 80, 1060, 640}
  end tell" >/dev/null
  sleep 3
  screencapture -x -o -l "$(swift tests/winid.swift Demo)" "$1"
  osascript -e 'tell application "Finder" to close front window' >/dev/null
}
records before; shot "$W/before.png"
records after;  shot "$W/after.png"
uv run --quiet --with pillow python docs/compose_demo.py "$W/before.png" "$W/after.png" docs
echo "wrote docs/finder-before.png docs/finder-after.png"
