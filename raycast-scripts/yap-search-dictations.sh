#!/bin/bash

# Required parameters:
# @raycast.schemaVersion 1
# @raycast.title Search Local Yap Dictations
# @raycast.mode fullOutput

# Optional parameters:
# @raycast.packageName Yap Offline Dictation
# @raycast.argument1 { "type": "text", "placeholder": "keyword" }
# @raycast.description Searches your local on-device Yap dictation history read-only with sqlite3.

set -euo pipefail

QUERY="${1:-}"
if [ -z "$QUERY" ]; then
  echo "Usage: provide a search keyword."
  exit 1
fi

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

SAFE_QUERY="$(printf '%s' "$QUERY" | sed "s/'/''/g")"
/usr/bin/sqlite3 -separator ' | ' "file:$DB?mode=ro"   "SELECT datetime(created_at / 1000, 'unixepoch', 'localtime'), word_count || 'w', replace(replace(trim(text), char(10), ' '), char(13), ' ') FROM dictations WHERE length(trim(text)) > 0 AND lower(text) LIKE '%' || lower('$SAFE_QUERY') || '%' ORDER BY created_at DESC LIMIT 20;"
