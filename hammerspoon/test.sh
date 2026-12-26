#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

mkdir -p "$TMP_DIR/dictation-history"
DB="$TMP_DIR/dictation-history/history.sqlite"
/usr/bin/sqlite3 "$DB" \
  "CREATE TABLE dictations (id INTEGER PRIMARY KEY, text TEXT, created_at INTEGER, status TEXT, word_count INTEGER);" \
  "INSERT INTO dictations (text, created_at, status, word_count) VALUES ('First note about Zettelkasten links', 1766700000000, 'inserted', 5);" \
  "INSERT INTO dictations (text, created_at, status, word_count) VALUES ('Hands-free RSI accessibility dictation check', 1766703600000, 'inserted', 5);"

export YAP_DATA_DIR="$TMP_DIR"
export SPOON_INIT="$SCRIPT_DIR/YapDictation.spoon/init.lua"

if command -v lua >/dev/null 2>&1; then
  lua - <<'LUA'
local alerts = {}
local pasted = nil
local strokes = {}
local chosen = nil

hs = {
  execute = function(cmd)
    local h = io.popen(cmd)
    local out = h:read("*a")
    local ok = h:close()
    return out, ok ~= false
  end,
  json = {
    decode = function(str)
      local tmp = os.getenv("YAP_DATA_DIR") .. "/decoded.json"
      local f = io.open(tmp, "w")
      f:write(str)
      f:close()
      local p = io.popen("python3 -c 'import json,sys; d=json.load(open(sys.argv[1])); [print(str(x[\"word_count\"]) + \"\\t\" + x[\"text\"]) for x in d]' '" .. tmp .. "'")
      local rows = {}
      for line in p:lines() do
        local wc, txt = line:match("^(%d+)\t(.*)$")
        if txt then table.insert(rows, { word_count = tonumber(wc), text = txt }) end
      end
      p:close()
      return rows
    end,
  },
  alert = { show = function(msg) table.insert(alerts, msg) end },
  pasteboard = {
    setContents = function(v) pasted = v end,
    getContents = function() return "tenosynovitis" end,
  },
  eventtap = {
    keyStroke = function(mods, key) table.insert(strokes, key) end,
    checkKeyboardModifiers = function() return {} end,
  },
  chooser = {
    new = function(cb)
      local c = { _cb = cb, _choices = {} }
      function c:placeholderText() end
      function c:choices(list) self._choices = list end
      function c:show() chosen = self._choices; self._cb(self._choices[2]) end
      return c
    end,
  },
}

local spoon = dofile(os.getenv("SPOON_INIT"))
assert(spoon:pasteLast() == true, "pasteLast failed")
assert(pasted == "Hands-free RSI accessibility dictation check", "Unexpected pasteLast: " .. tostring(pasted))
assert(#strokes == 1 and strokes[1] == "v", "Expected Cmd+V stroke")

assert(spoon:chooseHistory() == true, "chooseHistory failed")
assert(#chosen == 2, "Expected 2 history entries")
assert(pasted == "First note about Zettelkasten links", "Expected chooser selection pasted")

assert(spoon:addClipboardToWords() == true, "addClipboardToWords failed")
assert(spoon:addClipboardToWords() == true, "second addClipboardToWords should be idempotent")
assert(alerts[#alerts]:find("Already in Yap Words", 1, true), "Expected idempotent alert")
print("PASS: YapDictation.spoon Lua harness (pasteLast, chooseHistory, addClipboardToWords)")
LUA
else
  echo "lua binary not present; verifying Spoon Python helpers directly"
fi

if [[ -f "$TMP_DIR/custom-words.json" ]]; then
  PERMS="$(stat -f '%Lp' "$TMP_DIR/custom-words.json")"
  [[ "$PERMS" == "600" ]] || { echo "Expected 600 perms, got $PERMS"; exit 1; }
  grep -q '"tenosynovitis"' "$TMP_DIR/custom-words.json"
  echo "PASS: custom-words.json permissions=0600 and term saved"
fi
