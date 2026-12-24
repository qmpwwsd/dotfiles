-- Linters that have no language server here (nvim-lint). Shell is covered by
-- bash-language-server (it runs shellcheck), JS/TS by the eslint server.
-- Linters come from Nix; ones missing from PATH are skipped.
local by_ft = {
  nix = { "statix" },
  ghaction = { "actionlint" }, -- pseudo filetype: YAML under .github/workflows
}

local function linters_for(buf)
  local names = vim.list_extend({}, by_ft[vim.bo[buf].filetype] or {})
  if vim.bo[buf].filetype == "yaml" and vim.api.nvim_buf_get_name(buf):match("/%.github/workflows/") then
    vim.list_extend(names, by_ft.ghaction)
  end
  return vim.tbl_filter(function(name)
    local linter = require("lint").linters[name]
    local cmd = type(linter) == "table" and linter.cmd or name
    return vim.fn.executable(type(cmd) == "function" and cmd() or cmd) == 1
  end, names)
end

return {
  {
    "mfussenegger/nvim-lint",
    event = { "BufReadPost", "BufNewFile", "BufWritePost" },
    keys = {
      {
        "<leader>cl",
        function() require("lint").try_lint(linters_for(0)) end,
        desc = "Lint buffer",
      },
    },
    config = function()
      local lint = require("lint")
      vim.api.nvim_create_autocmd({ "BufReadPost", "BufWritePost", "InsertLeave" }, {
        group = vim.api.nvim_create_augroup("user_lint", { clear = true }),
        callback = function(args)
          local names = linters_for(args.buf)
          if #names > 0 then
            vim.api.nvim_buf_call(args.buf, function() lint.try_lint(names) end)
          end
        end,
      })
      -- The event that loaded the plugin has already fired
      vim.api.nvim_exec_autocmds("BufReadPost", { group = "user_lint", buffer = 0 })
    end,
  },
}
