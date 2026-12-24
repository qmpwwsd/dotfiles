-- Format on save with conform (formatters from Nix); falls back to the LSP.
-- Toggle with :FormatToggle (global) or :FormatToggle! (this buffer).
local prettier = { "prettierd" }

return {
  "stevearc/conform.nvim",
  event = "BufWritePre",
  cmd = { "ConformInfo", "FormatToggle" },
  keys = {
    {
      "<leader>cf",
      function()
        require("conform").format({ async = true, lsp_format = "fallback" })
      end,
      mode = { "n", "x" },
      desc = "Format buffer/selection",
    },
  },
  opts = {
    formatters_by_ft = {
      lua = { "stylua" },
      nix = { "nixfmt" },
      sh = { "shfmt" },
      bash = { "shfmt" },
      python = { "ruff_organize_imports", "ruff_format" },
      rust = { "rustfmt" },
      go = { "gofumpt" }, -- stricter gofmt (from Nix)
      javascript = prettier,
      javascriptreact = prettier,
      typescript = prettier,
      typescriptreact = prettier,
      vue = prettier,
      svelte = prettier,
      css = prettier,
      scss = prettier,
      html = prettier,
      json = prettier,
      jsonc = prettier,
      yaml = prettier,
      markdown = prettier,
      graphql = prettier,
    },
    format_on_save = function(buf)
      if vim.g.autoformat == false or vim.b[buf].autoformat == false then
        return
      end
      return { timeout_ms = 1500, lsp_format = "fallback" }
    end,
  },
  init = function()
    vim.o.formatexpr = "v:lua.require'conform'.formatexpr()"
    vim.api.nvim_create_user_command("FormatToggle", function(cmd)
      local scope = cmd.bang and vim.b or vim.g
      scope.autoformat = scope.autoformat == false
      vim.notify(("Format on save %s (%s)"):format(scope.autoformat and "on" or "off", cmd.bang and "buffer" or "global"))
    end, { bang = true, desc = "Toggle format on save" })
  end,
}
