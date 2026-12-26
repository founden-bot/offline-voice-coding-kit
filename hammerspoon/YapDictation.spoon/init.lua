--- === YapDictation ===
---
--- Hands-free Hammerspoon Spoon for Yap, the 100% offline Mac dictation app.
--- Paste your latest dictation, fuzzy-search local SQLite history with hs.chooser,
--- and add highlighted terms directly to local custom-words.json (0600 atomic write).
--- Zero cloud requests, zero telemetry.
---
--- Download Yap for Mac: https://yapapp.cc/voice-coding?utm_source=github&utm_medium=hammerspoon&utm_campaign=yap-kit

local obj = {}
obj.__index = obj

obj.name = "YapDictation"
obj.version = "1.0.0"
obj.author = "Yap (O-mega Enterprise, Inc.) <hello@yapapp.cc>"
obj.homepage = "https://yapapp.cc/playbooks/rsi-accessibility-hands-free-dictation"
obj.license = "MIT"

obj.dataDirs = nil
obj.historyLimit = 80

local function shellQuote(s)
  return "'" .. tostring(s):gsub("'", "'\\''") .. "'"
end

local function fileExists(path)
  local f = io.open(path, "r")
  if f then
    f:close()
    return true
  end
  return false
end

function obj:getDataDirs()
  if self.dataDirs and #self.dataDirs > 0 then
    return self.dataDirs
  end
  local override = os.getenv("YAP_DATA_DIR")
  if override and override ~= "" then
    return { override }
  end
  local home = os.getenv("HOME") or ""
  return {
    home .. "/Library/Application Support/Yap",
    home .. "/Library/Containers/cc.yapapp.mac/Data/Library/Application Support/Yap",
  }
end

function obj:findHistoryDb()
  local override = os.getenv("YAP_HISTORY_DB")
  if override and override ~= "" and fileExists(override) then
    return override
  end
  for _, dir in ipairs(self:getDataDirs()) do
    local p = dir .. "/dictation-history/history.sqlite"
    if fileExists(p) then
      return p
    end
  end
  return nil
end

function obj:findWordsPath()
  local dirs = self:getDataDirs()
  for _, dir in ipairs(dirs) do
    local p = dir .. "/custom-words.json"
    if fileExists(p) then
      return p
    end
  end
  for _, dir in ipairs(dirs) do
    if fileExists(dir .. "/dictation-history/history.sqlite") then
      return dir .. "/custom-words.json"
    end
  end
  return dirs[1] .. "/custom-words.json"
end

function obj:readRecentDictations(limit)
  local db = self:findHistoryDb()
  if not db then
    return nil, "Yap local dictation history not found on this Mac."
  end
  local n = tonumber(limit) or self.historyLimit or 80
  local py = [[
import json, sqlite3, sys
conn = sqlite3.connect("file:" + sys.argv[1] + "?mode=ro", uri=True)
cur = conn.cursor()
cur.execute("SELECT id, text, created_at, word_count FROM dictations WHERE text IS NOT NULL AND trim(text) != '' ORDER BY created_at DESC LIMIT ?", (int(sys.argv[2]),))
rows = [{"id": r[0], "text": r[1], "created_at": r[2], "word_count": r[3] or 0} for r in cur.fetchall()]
conn.close()
print(json.dumps(rows, ensure_ascii=False))
]]
  local cmd = "python3 -c " .. shellQuote(py) .. " " .. shellQuote(db) .. " " .. tostring(n)
  local out, ok = hs.execute(cmd, false)
  if not ok or not out then
    return nil, "Could not read Yap SQLite history."
  end
  local decoded = hs.json.decode(out)
  return decoded or {}, nil
end

function obj:pasteLast()
  local rows, err = self:readRecentDictations(1)
  if not rows or #rows == 0 then
    hs.alert.show(err or "No Yap dictations found yet.")
    return false
  end
  local text = rows[1].text
  hs.pasteboard.setContents(text)
  hs.eventtap.keyStroke({ "cmd" }, "v")
  return true
end

function obj:chooseHistory()
  local rows, err = self:readRecentDictations(self.historyLimit)
  if not rows or #rows == 0 then
    hs.alert.show(err or "No Yap dictations found yet.")
    return false
  end
  local choices = {}
  for _, r in ipairs(rows) do
    local firstLine = tostring(r.text):gsub("[\r\n]+", " ")
    local sub = tostring(r.word_count) .. " words"
    table.insert(choices, {
      text = firstLine,
      subText = sub,
      fullText = r.text,
    })
  end
  local chooser = hs.chooser.new(function(choice)
    if not choice then return end
    hs.pasteboard.setContents(choice.fullText)
    local mods = hs.eventtap.checkKeyboardModifiers()
    if not (mods and mods.cmd) then
      hs.eventtap.keyStroke({ "cmd" }, "v")
    else
      hs.alert.show("Copied Yap dictation")
    end
  end)
  chooser:placeholderText("Search local Yap dictations (Enter to paste, Cmd+Enter to copy)")
  chooser:choices(choices)
  chooser:show()
  return true
end

function obj:addWord(word)
  local clean = tostring(word or ""):gsub("^%s+", ""):gsub("%s+$", "")
  if clean == "" then
    hs.alert.show("No text selected for Yap Words.")
    return false
  end
  local wordsPath = self:findWordsPath()
  local py = [[
import json, os, sys, tempfile
path, term = sys.argv[1], sys.argv[2].strip()
os.makedirs(os.path.dirname(path), exist_ok=True)
data = {"version": 1, "words": [], "declined": []}
if os.path.isfile(path):
    with open(path, "r", encoding="utf-8") as f:
        raw = json.load(f)
    if isinstance(raw, dict):
        data["version"] = raw.get("version", 1)
        data["words"] = list(raw.get("words", []))
        data["declined"] = list(raw.get("declined", []))
seen = {(e.get("word", "") if isinstance(e, dict) else str(e)).strip().lower() for e in data["words"]}
if term.lower() in seen:
    print("EXISTS")
    sys.exit(0)
data["words"].append({"word": term, "heard": []})
data["declined"] = [d for d in data["declined"] if str(d).strip().lower() != term.lower()]
fd, tmp = tempfile.mkstemp(prefix=".custom-words-", suffix=".json", dir=os.path.dirname(path))
with os.fdopen(fd, "w", encoding="utf-8") as f:
    json.dump(data, f, indent=2, ensure_ascii=False)
    f.write("\n")
os.chmod(tmp, 0o600)
os.replace(tmp, path)
print("ADDED")
]]
  local cmd = "python3 -c " .. shellQuote(py) .. " " .. shellQuote(wordsPath) .. " " .. shellQuote(clean)
  local out, ok = hs.execute(cmd, false)
  if not ok then
    hs.alert.show("Failed to update Yap Words.")
    return false
  end
  if tostring(out):find("EXISTS", 1, true) then
    hs.alert.show("Already in Yap Words: " .. clean)
  else
    hs.alert.show("Added to Yap Words: " .. clean)
  end
  return true
end

function obj:addClipboardToWords()
  local clip = hs.pasteboard.getContents()
  return self:addWord(clip)
end

function obj:openYap()
  if not hs.application.launchOrFocus("Yap") then
    hs.urlevent.openURL("https://yapapp.cc/voice-coding?utm_source=github&utm_medium=hammerspoon&utm_campaign=yap-kit")
  end
end

function obj:bindHotkeys(mapping)
  local spec = {
    pasteLast = hs.fnutils.partial(self.pasteLast, self),
    chooseHistory = hs.fnutils.partial(self.chooseHistory, self),
    addClipboardToWords = hs.fnutils.partial(self.addClipboardToWords, self),
    openYap = hs.fnutils.partial(self.openYap, self),
  }
  hs.spoons.bindHotkeysToSpec(spec, mapping)
  return self
end

return obj
