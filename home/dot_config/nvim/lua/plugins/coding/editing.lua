return {
  {
    -- Auto close/rename HTML/JSX/Vue tags
    "windwp/nvim-ts-autotag",
    event = { "BufReadPre", "BufNewFile" },
    opts = { opts = { enable_close_on_slash = false } },
  },
  {
    -- Correct commentstring inside Vue/JSX/HTML for native `gc` commenting
    "JoosepAlviste/nvim-ts-context-commentstring",
    event = "VeryLazy",
    opts = { enable_autocmd = false },
    config = function(_, opts)
      require("ts_context_commentstring").setup(opts)
      local get_option = vim.filetype.get_option
      ---@diagnostic disable-next-line: duplicate-set-field
      vim.filetype.get_option = function(filetype, option)
        if option == "commentstring" then
          return require("ts_context_commentstring.internal").calculate_commentstring() or get_option(filetype, option)
        end
        return get_option(filetype, option)
      end
    end,
  },
  {
    -- Split/join blocks, arrays, objects
    "Wansmer/treesj",
    keys = { { "<leader>m", function() require("treesj").toggle() end, desc = "Split/join block" } },
    opts = { use_default_keymaps = false, max_join_length = 999 },
  },
  {
    -- Turn "..." into `...` when typing ${ in JS/TS/Python
    "axelvc/template-string.nvim",
    ft = { "typescript", "typescriptreact", "javascript", "javascriptreact", "vue", "python", "html" },
    opts = {},
  },
}
