#!/usr/bin/env bash
# Install a local vocabulary pack from vocabulary/packs.json into Yap's local custom-words.json.
# 100% local, zero network access, atomic 0600 write, supports Mac Direct, Setapp, and Mac App Store.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
PACKS_JSON="$REPO_ROOT/vocabulary/packs.json"

usage() {
  cat <<'EOF'
Usage:
  ./scripts/install-words.sh --list
  ./scripts/install-words.sh <pack-id> [pack-id ...]
  ./scripts/install-words.sh --all

Environment overrides:
  YAP_DATA_DIR   Target a custom Yap data directory (useful for isolated tests)
EOF
}

if [[ $# -eq 0 ]]; then
  usage
  exit 1
fi

if [[ "$1" == "--help" || "$1" == "-h" ]]; then
  usage
  exit 0
fi

python3 - "$PACKS_JSON" "$@" <<'INNER_PY'
import json, os, sys, tempfile, shutil

packs_file = sys.argv[1]
args = sys.argv[2:]

with open(packs_file, "r", encoding="utf-8") as f:
    data = json.load(f)
packs = data.get("packs", {})

if "--list" in args:
    for pid, meta in packs.items():
        print(f"{pid:24s} ({len(meta.get('words', [])):3d} words) - {meta.get('name', '')}")
    sys.exit(0)

if "--all" in args:
    selected = list(packs.keys())
else:
    unknown = [a for a in args if a not in packs]
    if unknown:
        sys.stderr.write(f"Unknown pack(s): {', '.join(unknown)}\nAvailable: {', '.join(packs.keys())}\n")
        sys.exit(2)
    selected = args

def resolve_yap_dir():
    override = os.environ.get("YAP_DATA_DIR", "").strip()
    if override:
        return override
    home = os.path.expanduser("~")
    candidates = [
        os.path.join(home, "Library", "Application Support", "Yap"),
        os.path.join(home, "Library", "Containers", "cc.yapapp.mac", "Data", "Library", "Application Support", "Yap"),
    ]
    for c in candidates:
        if os.path.isdir(c):
            return c
    return candidates[0]

target_dir = resolve_yap_dir()
os.makedirs(target_dir, exist_ok=True)
words_path = os.path.join(target_dir, "custom-words.json")

existing = {"version": 1, "words": [], "declined": []}
if os.path.isfile(words_path):
    with open(words_path, "r", encoding="utf-8") as f:
        raw = json.load(f)
    if isinstance(raw, dict):
        existing["version"] = raw.get("version", 1)
        existing["words"] = list(raw.get("words", []))
        existing["declined"] = list(raw.get("declined", []))
    elif isinstance(raw, list):
        existing["words"] = list(raw)
    shutil.copy2(words_path, words_path + ".bak")

seen = set()
for entry in existing["words"]:
    w = entry.get("word", "") if isinstance(entry, dict) else str(entry)
    if w:
        seen.add(w.strip().lower())

declined_lower = {str(d).strip().lower() for d in existing.get("declined", []) if str(d).strip()}

added = 0
skipped_declined = 0
for pid in selected:
    for term in packs[pid].get("words", []):
        clean = str(term).strip()
        if not clean:
            continue
        key = clean.lower()
        if key in declined_lower:
            skipped_declined += 1
            continue
        if key in seen:
            continue
        existing["words"].append({"word": clean, "heard": []})
        seen.add(key)
        added += 1

fd, tmp_path = tempfile.mkstemp(prefix=".custom-words-", suffix=".json", dir=target_dir)
try:
    with os.fdopen(fd, "w", encoding="utf-8") as f:
        json.dump(existing, f, indent=2, ensure_ascii=False)
        f.write("\n")
    os.chmod(tmp_path, 0o600)
    os.replace(tmp_path, words_path)
finally:
    if os.path.exists(tmp_path):
        os.unlink(tmp_path)

print(f"Installed {added} new term(s) from {', '.join(selected)} into {words_path} (total: {len(existing['words'])}, respected {skipped_declined} declined).")
INNER_PY
