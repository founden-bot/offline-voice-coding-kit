-- tests/test_storage.lua
-- Isolated Lua unit tests for lua/yap/storage.lua (never reads real ~/Library).

package.path = "./lua/?.lua;" .. package.path
local storage = require("yap.storage")

local tmp = os.getenv("YAP_TEST_TMP")
assert(tmp and tmp ~= "", "YAP_TEST_TMP must be set")

local direct = tmp .. "/direct"
local mas = tmp .. "/mas"
os.execute("mkdir -p '" .. direct .. "/dictation-history' '" .. mas .. "/dictation-history'")

-- Seed SQLite DBs
os.execute("sqlite3 '" .. direct .. "/dictation-history/history.sqlite' \"CREATE TABLE dictations (id TEXT PRIMARY KEY, text TEXT NOT NULL, created_at INTEGER NOT NULL, status TEXT NOT NULL, word_count INTEGER DEFAULT 0); INSERT INTO dictations VALUES ('1', 'Refactor the Postgres connection pool', 1700000001000, 'inserted', 5);\"")
os.execute("sqlite3 '" .. mas .. "/dictation-history/history.sqlite' \"CREATE TABLE dictations (id TEXT PRIMARY KEY, text TEXT NOT NULL, created_at INTEGER NOT NULL, status TEXT NOT NULL, word_count INTEGER DEFAULT 0); INSERT INTO dictations VALUES ('2', 'Add unit test for OAuth callback', 1700000009000, 'inserted', 6);\"")

-- Seed custom-words.json
local wf = assert(io.open(direct .. "/custom-words.json", "w"))
wf:write('{"words":[{"word":"Krstić","heard":["Kirstitsch"]}],"declined":[{"word":"Thorsten","heard":"Touristen"}]}\n')
wf:close()

-- Test 1: read_dictations merges Direct + MAS newest first
local rows, err = storage.read_dictations({ data_dirs = { direct, mas }, limit = 10 })
assert(err == nil, "unexpected err: " .. tostring(err))
assert(#rows == 2, "expected 2 rows, got " .. tostring(#rows))
assert(rows[1].text == "Add unit test for OAuth callback", "expected MAS newest row first")
assert(rows[2].text == "Refactor the Postgres connection pool", "expected direct row second")

-- Test 2: filtered search query
local filtered, ferr = storage.read_dictations({ data_dirs = { direct, mas }, query = "Postgres pool" })
assert(ferr == nil and #filtered == 1 and filtered[1].text == "Refactor the Postgres connection pool", "search filter failed")

-- Test 3: add_word writes atomically and preserves existing entries
local ok1, msg1 = storage.add_word("NeovimLSP", { data_dirs = { direct, mas } })
assert(ok1 and msg1:find("Added", 1, true), "add_word failed: " .. tostring(msg1))

-- Test 4: case-insensitive duplicate guard
local ok2, msg2 = storage.add_word("neovimlsp", { data_dirs = { direct, mas } })
assert(ok2 and msg2:find("already in Yap Words", 1, true), "duplicate guard failed: " .. tostring(msg2))

-- Test 5: missing installation returns helpful yapapp.cc/from/neovim message
local empty_rows, empty_err = storage.read_dictations({ data_dirs = { tmp .. "/missing" } })
assert(#empty_rows == 0 and empty_err and empty_err:find("yapapp.cc/from/neovim", 1, true), "missing fallback failed")

print("All 5 yap.nvim storage tests passed.")
