#!/bin/zsh
set -euo pipefail

# Yap for PopClip: adds the selected word or phrase to Yap's local custom-words.json.
# Supports Direct download, Setapp, and Mac App Store editions. Zero network access.

TERM_TEXT="${POPCLIP_TEXT:-}"
if [[ -z "$TERM_TEXT" && ! -t 0 ]]; then
  TERM_TEXT="$(cat)"
fi

/usr/bin/env python3 - "$TERM_TEXT" <<'PY'
import json, os, pathlib, subprocess, sys

raw = (sys.argv[1] if len(sys.argv) > 1 else "").strip()
term = " ".join(raw.split()).strip()
if not term:
    print("No text selected")
    sys.exit(0)
if len(term) > 80:
    print("Selection too long (max 80 chars for Yap Words)")
    sys.exit(1)

home = pathlib.Path(os.environ.get("HOME", ""))
override = os.environ.get("YAP_DATA_DIR", "").strip()
candidates = []
if override:
    candidates.append(pathlib.Path(override))
else:
    candidates.extend([
        home / "Library" / "Application Support" / "Yap",
        home / "Library" / "Containers" / "cc.yapapp.mac" / "Data" / "Library" / "Application Support" / "Yap",
    ])

existing_dirs = [d for d in candidates if d.exists()]
if not existing_dirs:
    if os.environ.get("YAP_NO_OPEN") != "1":
        subprocess.run(["/usr/bin/open", "https://yapapp.cc/from/popclip"], check=False)
    print("Yap is not installed yet. Opened yapapp.cc/from/popclip")
    sys.exit(0)

def dir_mtime(d: pathlib.Path) -> float:
    for rel in ("custom-words.json", "dictation-history/history.sqlite"):
        p = d / rel
        if p.exists():
            return p.stat().st_mtime
    return d.stat().st_mtime

target_dir = max(existing_dirs, key=dir_mtime)
words_path = target_dir / "custom-words.json"

words = []
declined = []
if words_path.exists():
    try:
        data = json.loads(words_path.read_text(encoding="utf-8"))
        if isinstance(data.get("words"), list):
            words = [
                {"word": item["word"], "heard": list(item["heard"])}
                for item in data["words"]
                if isinstance(item, dict)
                and isinstance(item.get("word"), str)
                and isinstance(item.get("heard"), list)
                and all(isinstance(h, str) for h in item["heard"])
            ]
        if isinstance(data.get("declined"), list):
            declined = [
                {"word": item["word"], "heard": item["heard"]}
                for item in data["declined"]
                if isinstance(item, dict)
                and isinstance(item.get("word"), str)
                and isinstance(item.get("heard"), str)
            ][-2000:]
    except Exception:
        pass

if any(item["word"].casefold() == term.casefold() for item in words):
    print(f'"{term}" is already in Yap Words')
    sys.exit(0)

words.append({"word": term, "heard": []})
target_dir.mkdir(parents=True, exist_ok=True)
tmp_path = target_dir / "custom-words.json.tmp"
payload = json.dumps({"words": words, "declined": declined}) + "\n"
fd = os.open(tmp_path, os.O_WRONLY | os.O_CREAT | os.O_TRUNC, 0o600)
with os.fdopen(fd, "w", encoding="utf-8") as fh:
    fh.write(payload)
os.replace(tmp_path, words_path)
print(f'Added "{term}" to Yap Words')
PY
