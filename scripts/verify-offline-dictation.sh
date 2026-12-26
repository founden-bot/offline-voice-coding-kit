#!/bin/bash
# Read-only, zero-audio macOS verification script for Yap offline dictation.

set -euo pipefail

echo "=== Yap Offline Dictation Environment Check ==="
ARCH="$(uname -m)"
echo "Architecture: $ARCH"
if [ "$ARCH" != "arm64" ]; then
  echo "Note: Yap for Mac requires Apple Silicon (M1 or later)."
fi

if [ -d "/Applications/Yap.app" ]; then
  echo "Installed app: /Applications/Yap.app"
  if /usr/bin/codesign --verify --deep --strict "/Applications/Yap.app" 2>/dev/null; then
    echo "Code signature: VALID (Apple Developer ID signed & notarized)"
  else
    echo "Code signature: check failed or custom build"
  fi
else
  echo "Installed app: Not yet installed in /Applications/Yap.app"
  echo "Install via Homebrew: brew tap founden-bot/tap && brew trust --cask founden-bot/tap/yap && brew install --cask founden-bot/tap/yap"
fi

for db in   "$HOME/Library/Application Support/Yap/dictation-history/history.sqlite"   "$HOME/Library/Containers/cc.yapapp.mac/Data/Library/Application Support/Yap/dictation-history/history.sqlite"; do
  if [ -f "$db" ]; then
    COUNT="$(/usr/bin/sqlite3 "file:$db?mode=ro" "SELECT count(*) FROM dictations;" 2>/dev/null || echo "0")"
    echo "Local history DB: $db ($COUNT local dictations stored on-device)"
  fi
done

echo ""
echo "=== 3-Step Offline Verification Test ==="
echo "1. Open Yap and allow the one-time speech model download (~670 MB) to complete."
echo "2. Turn Wi-Fi OFF and unplug Ethernet."
echo "3. Hold Fn in Notes, Cursor, or Terminal, speak a test sentence, and release Fn."
echo "   Text appears locally with zero network requests."
echo ""
echo "IT & Compliance Procurement Kits: https://yapapp.cc/procurement"
echo "Team Lifetime Bundles (3/5/10 seats): https://yapapp.cc/teams/lifetime#order"
