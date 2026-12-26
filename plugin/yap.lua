-- plugin/yap.lua
if vim.g.loaded_yap_nvim == 1 then
  return
end
vim.g.loaded_yap_nvim = 1

vim.api.nvim_create_user_command("YapLast", function()
  require("yap").insert_last()
end, { desc = "Insert your most recent local Yap dictation at cursor" })

vim.api.nvim_create_user_command("YapHistory", function(opts)
  require("yap").pick_history(opts.args)
end, { nargs = "?", desc = "Search and insert past local Yap dictations" })

vim.api.nvim_create_user_command("YapAddWord", function(opts)
  require("yap").add_word(opts.args)
end, { nargs = "?", desc = "Add word under cursor (or argument) to Yap local Words vocabulary" })

vim.api.nvim_create_user_command("YapTranscribe", function(opts)
  require("yap").transcribe_file(opts.args)
end, { nargs = 1, complete = "file", desc = "Transcribe a local audio file via yap-transcribe and insert at cursor" })
