-- lua/yap/init.lua
-- yap.nvim: Local offline voice dictation history, custom Words vocabulary, and audio transcription inside Neovim.

local storage = require("yap.storage")

local M = {}

M.config = {
  data_dirs = nil,
  history_limit = 30,
  transcribe_cmd = "yap-transcribe",
}

function M.setup(opts)
  M.config = vim.tbl_deep_extend("force", M.config, opts or {})
end

local function insert_text(text)
  local lines = vim.split(text, "\n", { plain = true })
  vim.api.nvim_put(lines, "c", true, true)
end

function M.insert_last()
  local rows, err = storage.read_dictations({ limit = 1, data_dirs = M.config.data_dirs })
  if err then
    vim.notify(err, vim.log.levels.WARN, { title = "Yap" })
    return
  end
  if #rows == 0 then
    vim.notify("No Yap dictations recorded yet.", vim.log.levels.INFO, { title = "Yap" })
    return
  end
  insert_text(rows[1].text)
end

function M.pick_history(query)
  local rows, err = storage.read_dictations({
    limit = M.config.history_limit,
    query = query or "",
    data_dirs = M.config.data_dirs,
  })
  if err then
    vim.notify(err, vim.log.levels.WARN, { title = "Yap" })
    return
  end
  if #rows == 0 then
    vim.notify("No matching Yap dictations found.", vim.log.levels.INFO, { title = "Yap" })
    return
  end
  vim.ui.select(rows, {
    prompt = "Insert Yap dictation:",
    format_item = function(item)
      local preview = item.text:sub(1, 90)
      if #item.text > 90 then preview = preview .. "..." end
      return string.format("[%d words] %s", item.word_count, preview)
    end,
  }, function(choice)
    if choice then
      insert_text(choice.text)
    end
  end)
end

function M.add_word(word)
  local term = (word and word ~= "") and word or vim.fn.expand("<cword>")
  local ok, msg = storage.add_word(term, { data_dirs = M.config.data_dirs })
  vim.notify(msg, ok and vim.log.levels.INFO or vim.log.levels.WARN, { title = "Yap" })
end

function M.transcribe_file(filepath)
  if not filepath or filepath == "" then
    vim.notify("Usage: :YapTranscribe <path-to-audio-file>", vim.log.levels.WARN, { title = "Yap" })
    return
  end
  if vim.fn.executable(M.config.transcribe_cmd) ~= 1 then
    vim.notify(
      "yap-transcribe CLI not found. Install founden-bot/yap-mcp or get Yap at https://yapapp.cc/from/neovim",
      vim.log.levels.WARN,
      { title = "Yap" }
    )
    return
  end
  vim.notify("Transcribing locally with Yap...", vim.log.levels.INFO, { title = "Yap" })
  vim.system({ M.config.transcribe_cmd, filepath }, { text = true }, function(obj)
    vim.schedule(function()
      if obj.code ~= 0 then
        vim.notify("Yap transcription failed: " .. (obj.stderr or "unknown error"), vim.log.levels.ERROR, { title = "Yap" })
        return
      end
      local out = vim.trim(obj.stdout or "")
      if out == "" then
        vim.notify("No speech detected in audio file.", vim.log.levels.INFO, { title = "Yap" })
        return
      end
      insert_text(out)
    end)
  end)
end

return M
