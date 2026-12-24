local group = vim.api.nvim_create_augroup("user", { clear = true })
local autocmd = vim.api.nvim_create_autocmd

autocmd("TextYankPost", {
  group = group,
  desc = "Highlight yanked text",
  callback = function()
    vim.hl.on_yank()
  end,
})

autocmd("FileType", {
  group = group,
  pattern = { "json", "jsonc" },
  desc = "No conceal or spell in JSON",
  callback = function()
    vim.wo.spell = false
    vim.wo.conceallevel = 0
  end,
})

autocmd("CursorHold", {
  group = group,
  desc = "Show line diagnostics on hover",
  callback = function()
    vim.diagnostic.open_float(nil, { focusable = false, scope = "line" })
  end,
})

autocmd("BufReadPost", {
  group = group,
  desc = "Restore cursor position",
  callback = function(args)
    local mark = vim.api.nvim_buf_get_mark(args.buf, '"')
    if mark[1] > 0 and mark[1] <= vim.api.nvim_buf_line_count(args.buf) then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

autocmd({ "BufReadPre", "BufNewFile", "BufFilePost", "BufWritePre" }, {
  group = group,
  desc = "No undo history, swap file or saved registers for secrets",
  callback = function(args)
    if require("config.secrets").is_secret(vim.api.nvim_buf_get_name(args.buf)) then
      vim.bo[args.buf].undofile = false
      vim.bo[args.buf].swapfile = false
      vim.o.shadafile = "NONE" -- this session's yanks and history aren't saved
    end
  end,
})
