#!/bin/zsh
set -euo pipefail

# Yap for PopClip: reads the newest dictation from Yap's local history.sqlite (read-only).
# Supports Direct download, Setapp, and Mac App Store editions. Zero network access.

/usr/bin/env python3 <<'PY'
import json, os, pathlib, subprocess, sys

home = pathlib.Path(os.environ.get("HOME", ""))
override = os.environ.get("YAP_DATA_DIR", "").strip()
candidates = []
if override:
    candidates.append(pathlib.Path(override) / "dictation-history" / "history.sqlite")
else:
    candidates.extend([
        home / "Library" / "Application Support" / "Yap" / "dictation-history" / "history.sqlite",
        home / "Library" / "Containers" / "cc.yapapp.mac" / "Data" / "Library" / "Application Support" / "Yap" / "dictation-history" / "history.sqlite",
    ])

dbs = [p for p in candidates if p.exists()]
if not dbs:
    if os.environ.get("YAP_NO_OPEN") != "1":
        subprocess.run(["/usr/bin/open", "https://yapapp.cc/from/popclip"], check=False)
    sys.exit(1)

best_row = None
sql = "SELECT text, created_at FROM dictations WHERE length(trim(text)) > 0 ORDER BY created_at DESC LIMIT 1"
for db in dbs:
    proc = subprocess.run(
        ["/usr/bin/sqlite3", "-readonly", "-json", str(db), sql],
        capture_output=True,
        text=True,
        check=False,
    )
    if proc.returncode == 0 and proc.stdout.strip():
        rows = json.loads(proc.stdout)
        if rows:
            row = rows[0]
            if best_row is None or (row.get("created_at", 0) > best_row.get("created_at", 0)):
                best_row = row

if not best_row:
    sys.exit(1)

sys.stdout.write(best_row["text"])
PY
