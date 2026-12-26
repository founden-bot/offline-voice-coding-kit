-- lua/yap/storage.lua
-- Local-only reader/writer for Yap dictation history (history.sqlite) and custom Words (custom-words.json).
-- Supports macOS (Direct, Setapp, Mac App Store), Windows (%APPDATA%\Yap), and Linux (~/.config/Yap).

local M = {}

local function file_exists(path)
  local f = io.open(path, "r")
  if f then
    f:close()
    return true
  end
  return false
end

local function shell_quote(s)
  return "'" .. tostring(s):gsub("'", "'\\''") .. "'"
end

function M.default_data_dirs()
  local dirs = {}
  local override = os.getenv("YAP_DATA_DIR")
  if override and override ~= "" then
    table.insert(dirs, override)
    return dirs
  end
  local home = os.getenv("HOME") or ""
  if home ~= "" then
    table.insert(dirs, home .. "/Library/Application Support/Yap")
    table.insert(dirs, home .. "/Library/Containers/cc.yapapp.mac/Data/Library/Application Support/Yap")
    table.insert(dirs, home .. "/.config/Yap")
  end
  local appdata = os.getenv("APPDATA") or ""
  if appdata ~= "" then
    table.insert(dirs, appdata .. "\\Yap")
  end
  return dirs
end

function M.find_history_dbs(custom_dirs)
  local found = {}
  for _, dir in ipairs(custom_dirs or M.default_data_dirs()) do
    local p = dir .. "/dictation-history/history.sqlite"
    if file_exists(p) then
      table.insert(found, p)
    end
  end
  return found
end

function M.find_words_file(custom_dirs)
  local dirs = custom_dirs or M.default_data_dirs()
  for _, dir in ipairs(dirs) do
    local p = dir .. "/custom-words.json"
    if file_exists(p) then
      return p
    end
  end
  for _, dir in ipairs(dirs) do
    local db = dir .. "/dictation-history/history.sqlite"
    if file_exists(db) then
      return dir .. "/custom-words.json"
    end
  end
  return nil
end

local function like_pattern(word)
  local escaped = tostring(word):gsub("\\", "\\\\"):gsub("%%", "\\%%"):gsub("_", "\\_"):gsub("'", "''")
  return "'%" .. escaped .. "%'"
end

-- Queries sqlite3 read-only using unit-separator delimited rows (zero external JSON dependency).
function M.read_dictations(opts)
  opts = opts or {}
  local limit = tonumber(opts.limit) or 25
  local query = opts.query or ""
  local dbs = M.find_history_dbs(opts.data_dirs)
  if #dbs == 0 then
    return {}, "Yap dictation history not found on this machine. Get Yap at https://yapapp.cc/from/neovim"
  end

  local filters = {}
  for word in tostring(query):gmatch("%S+") do
    table.insert(filters, " AND text LIKE " .. like_pattern(word) .. " ESCAPE '\\'")
  end
  local sql = "SELECT created_at, replace(replace(text, char(10), ' '), char(13), ' '), coalesce(word_count, 0) "
    .. "FROM dictations WHERE length(trim(text)) > 0"
    .. table.concat(filters, "")
    .. " ORDER BY created_at DESC LIMIT " .. tostring(limit) .. ";"

  local rows = {}
  for _, db in ipairs(dbs) do
    local cmd = "sqlite3 -readonly -separator $'\\x1f' " .. shell_quote(db) .. " " .. shell_quote(sql)
    local handle = io.popen(cmd, "r")
    if handle then
      for line in handle:lines() do
        local ts, txt, wc = line:match("^([^\x1f]+)\x1f(.*)\x1f(%d+)$")
        if ts and txt then
          table.insert(rows, {
            created_at = tonumber(ts) or 0,
            text = txt,
            word_count = tonumber(wc) or 0,
          })
        end
      end
      handle:close()
    end
  end

  table.sort(rows, function(a, b) return a.created_at > b.created_at end)
  while #rows > limit do
    table.remove(rows)
  end
  return rows, nil
end

-- Minimal JSON string escape for atomic custom-words.json updates when running outside Neovim.
local function json_escape(s)
  return tostring(s)
    :gsub("\\", "\\\\")
    :gsub('"', '\\"')
    :gsub("\n", "\\n")
    :gsub("\r", "\\r")
    :gsub("\t", "\\t")
end

-- Adds a single word to Yap's local custom-words.json safely via Python3 (atomic 0600 write),
-- preserving existing words, heard mappings, and declined proposals.
function M.add_word(term, opts)
  opts = opts or {}
  local cleaned = tostring(term or ""):gsub("%s+", " "):gsub("^%s+", ""):gsub("%s+$", "")
  if cleaned == "" then
    return false, "No word provided"
  end
  if #cleaned > 80 then
    return false, "Word too long (max 80 characters)"
  end
  local words_path = M.find_words_file(opts.data_dirs)
  if not words_path then
    return false, "Yap is not installed on this machine yet. Get Yap at https://yapapp.cc/from/neovim"
  end

  local py = [[
import json, os, pathlib, sys
p = pathlib.Path(sys.argv[1])
term = sys.argv[2]
words, declined = [], []
if p.exists():
    d = json.loads(p.read_text(encoding="utf-8"))
    if isinstance(d.get("words"), list):
        words = [{"word": x["word"], "heard": list(x["heard"])} for x in d["words"] if isinstance(x, dict) and isinstance(x.get("word"), str) and isinstance(x.get("heard"), list)]
    if isinstance(d.get("declined"), list):
        declined = [{"word": x["word"], "heard": x["heard"]} for x in d["declined"] if isinstance(x, dict) and isinstance(x.get("word"), str) and isinstance(x.get("heard"), str)][-2000:]
if any(x["word"].casefold() == term.casefold() for x in words):
    print("EXISTS")
    sys.exit(0)
words.append({"word": term, "heard": []})
p.parent.mkdir(parents=True, exist_ok=True)
tmp = p.parent / (p.name + ".tmp")
fd = os.open(tmp, os.O_WRONLY | os.O_CREAT | os.O_TRUNC, 0o600)
with os.fdopen(fd, "w", encoding="utf-8") as fh:
    fh.write(json.dumps({"words": words, "declined": declined}) + "\n")
os.replace(tmp, p)
print("ADDED")
]]
  local cmd = "python3 -c " .. shell_quote(py) .. " " .. shell_quote(words_path) .. " " .. shell_quote(cleaned)
  local h = io.popen(cmd, "r")
  if not h then
    return false, "Failed to update " .. words_path
  end
  local out = (h:read("*a") or ""):gsub("%s+$", "")
  h:close()
  if out == "EXISTS" then
    return true, '"' .. cleaned .. '" is already in Yap Words'
  elseif out == "ADDED" then
    return true, 'Added "' .. cleaned .. '" to Yap Words'
  else
    return false, "Could not update Yap Words (" .. json_escape(out) .. ")"
  end
end

return M
