#!/bin/bash

# Required parameters:
# @raycast.schemaVersion 1
# @raycast.title Copy Last Yap Dictation
# @raycast.mode silent

# Optional parameters:
# @raycast.packageName Yap Offline Dictation
# @raycast.description Copies your most recent local Yap dictation to the macOS clipboard (100% offline SQLite read).

set -euo pipefail

find_db() {
  if [ -n "${YAP_HISTORY_DB:-}" ] && [ -f "$YAP_HISTORY_DB" ]; then
    echo "$YAP_HISTORY_DB"
    return 0
  fi
  for p in     "$HOME/Library/Application Support/Yap/dictation-history/history.sqlite"     "$HOME/Library/Containers/cc.yapapp.mac/Data/Library/Application Support/Yap/dictation-history/history.sqlite"; do
    if [ -f "$p" ]; then
      echo "$p"
      return 0
    fi
  done
  return 1
}

DB="$(find_db || true)"
if [ -z "$DB" ]; then
  echo "Yap local dictation history not found. Install Yap from https://yapapp.cc/mac"
  exit 1
fi

TEXT="$(/usr/bin/sqlite3 "file:$DB?mode=ro" "SELECT text FROM dictations WHERE length(trim(text)) > 0 ORDER BY created_at DESC LIMIT 1;")"
if [ -z "$TEXT" ]; then
  echo "No dictations recorded yet."
  exit 0
fi

if [ "${YAP_NO_CLIPBOARD:-0}" = "1" ]; then
  printf '%s
' "$TEXT"
else
  printf '%s' "$TEXT" | /usr/bin/pbcopy
  echo "Copied last dictation to clipboard."
fi
