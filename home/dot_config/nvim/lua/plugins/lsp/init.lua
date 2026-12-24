-- Native LSP (vim.lsp.config/enable). nvim-lspconfig only supplies default
-- server configs; overrides live in after/lsp/<server>.lua. Servers are
-- installed by Nix; ones missing from PATH (e.g. on another machine) are skipped.
local servers = {
  "basedpyright",
  "bashls",
  "cssls",
  "emmet_language_server",
  "eslint",
  "gopls",
  "html",
  "jsonls",
  "lua_ls",
  "nixd",
  "rust_analyzer",
  "tailwindcss",
  "vtsls",
  "vue_ls",
  "yamlls",
}

local function installed(name)
  local cmd = (vim.lsp.config[name] or {}).cmd
  return type(cmd) == "function" or (type(cmd) == "table" and vim.fn.executable(cmd[1]) == 1)
end

local function on_attach(args)
  local client = vim.lsp.get_client_by_id(args.data.client_id)
  local buf = args.buf
  local function map(lhs, rhs, desc, mode)
    vim.keymap.set(mode or "n", lhs, rhs, { buffer = buf, silent = true, desc = desc })
  end

  map("gd", vim.lsp.buf.definition, "Go to definition")
  map("gvd", function() vim.cmd.vsplit() vim.lsp.buf.definition() end, "Definition in vsplit")
  map("ghd", function() vim.cmd.split() vim.lsp.buf.definition() end, "Definition in split")
  map("gr", vim.lsp.buf.references, "References")
  map("gi", vim.lsp.buf.implementation, "Implementation")
  -- Built-in hover, rename and code actions (rounded borders via winborder);
  -- lists open in Trouble.
  map("K", function() vim.lsp.buf.hover() end, "Hover docs")
  map("<leader>ca", vim.lsp.buf.code_action, "Code action", { "n", "x" })
  map("<leader>rn", vim.lsp.buf.rename, "Rename symbol")
  map("[d", function() vim.diagnostic.jump({ count = -1, float = true }) end, "Previous diagnostic")
  map("]d", function() vim.diagnostic.jump({ count = 1, float = true }) end, "Next diagnostic")
  map("gh", "<cmd>Trouble lsp toggle focus=false win.position=right<CR>", "Defs, refs, impls (Trouble)")
  map("<leader>gd", "<cmd>Trouble lsp_definitions toggle<CR>", "Definitions (Trouble)")
  map("<leader>gr", "<cmd>Trouble lsp_references toggle<CR>", "References (Trouble)")

  if client and client:supports_method("textDocument/codeAction") then
    map("gs", function()
      vim.lsp.buf.code_action({ context = { only = { "source.organizeImports" }, diagnostics = {} }, apply = true })
    end, "Organize imports")
  end

  if client and client:supports_method("textDocument/inlayHint") then
    vim.lsp.inlay_hint.enable(true, { bufnr = buf })
    map("<leader>ih", function()
      vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = buf }), { bufnr = buf })
    end, "Toggle inlay hints")
  end
end

return {
  {
    "neovim/nvim-lspconfig",
    event = { "BufReadPre", "BufNewFile" },
    dependencies = { "saghen/blink.cmp" },
    config = function()
      vim.lsp.log.set_level(vim.log.levels.WARN)
      vim.lsp.config("*", { capabilities = require("blink.cmp").get_lsp_capabilities() })
      vim.api.nvim_create_autocmd("LspAttach", {
        group = vim.api.nvim_create_augroup("user_lsp_attach", { clear = true }),
        callback = on_attach,
      })
      vim.lsp.enable(vim.tbl_filter(installed, servers))
    end,
  },
}
