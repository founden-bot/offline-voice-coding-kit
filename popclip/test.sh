#!/bin/zsh
set -euo pipefail

HERE="${0:A:h}"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

DIRECT="$TMP/Library/Application Support/Yap"
MAS="$TMP/Library/Containers/cc.yapapp.mac/Data/Library/Application Support/Yap"
mkdir -p "$DIRECT/dictation-history" "$MAS/dictation-history"

cat > "$DIRECT/custom-words.json" <<'JSON'
{"words":[{"word":"Krstić","heard":["Kirstitsch"]}],"declined":[{"word":"Thorsten","heard":"Touristen"}]}
JSON

OUT1="$(HOME="$TMP" YAP_NO_OPEN=1 POPCLIP_TEXT="  PostgreSQL  " "$HERE/Yap.popclipext/add-word.sh")"
[[ "$OUT1" == 'Added "PostgreSQL" to Yap Words' ]] || { echo "FAIL add: $OUT1"; exit 1; }

OUT2="$(HOME="$TMP" YAP_NO_OPEN=1 POPCLIP_TEXT="postgresql" "$HERE/Yap.popclipext/add-word.sh")"
[[ "$OUT2" == '"postgresql" is already in Yap Words' ]] || { echo "FAIL dup: $OUT2"; exit 1; }

/usr/bin/env python3 - "$DIRECT/custom-words.json" <<'PY'
import json, os, stat, sys
p = sys.argv[1]
d = json.loads(open(p, encoding="utf-8").read())
assert len(d["words"]) == 2, f"expected 2 words, got {d['words']}"
assert d["words"][0] == {"word": "Krstić", "heard": ["Kirstitsch"]}
assert d["words"][1] == {"word": "PostgreSQL", "heard": []}
assert d["declined"] == [{"word": "Thorsten", "heard": "Touristen"}]
mode = stat.S_IMODE(os.stat(p).st_mode)
assert mode == 0o600, f"expected 0600, got {oct(mode)}"
PY

/usr/bin/sqlite3 "$DIRECT/dictation-history/history.sqlite" \
  "CREATE TABLE dictations (id TEXT PRIMARY KEY, text TEXT NOT NULL, created_at INTEGER NOT NULL, status TEXT NOT NULL);
   INSERT INTO dictations VALUES ('1', 'Older direct dictation', 1700000001000, 'inserted');"
/usr/bin/sqlite3 "$MAS/dictation-history/history.sqlite" \
  "CREATE TABLE dictations (id TEXT PRIMARY KEY, text TEXT NOT NULL, created_at INTEGER NOT NULL, status TEXT NOT NULL);
   INSERT INTO dictations VALUES ('2', 'Newest Mac App Store dictation', 1700000009000, 'inserted');"

LAST="$(HOME="$TMP" YAP_NO_OPEN=1 "$HERE/Yap.popclipext/paste-last.sh")"
[[ "$LAST" == "Newest Mac App Store dictation" ]] || { echo "FAIL last: $LAST"; exit 1; }

EMPTY="$TMP/empty-home"
mkdir -p "$EMPTY"
MISS="$(HOME="$EMPTY" YAP_NO_OPEN=1 POPCLIP_TEXT="Claude" "$HERE/Yap.popclipext/add-word.sh")"
[[ "$MISS" == *"yapapp.cc/from/popclip"* ]] || { echo "FAIL missing: $MISS"; exit 1; }

echo "All 6 Yap for PopClip tests passed."
