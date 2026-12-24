return {
  {
    -- Project-wide find & replace with a live, editable results buffer
    "MagicDuck/grug-far.nvim",
    cmd = "GrugFar",
    keys = {
      { "<leader>ss", function() require("grug-far").open() end, desc = "Search & replace (project)" },
      {
        "<leader>sw",
        function() require("grug-far").open({ prefills = { search = vim.fn.expand("<cword>") } }) end,
        desc = "Search & replace word",
      },
      {
        "<leader>sf",
        function()
          require("grug-far").open({ prefills = { search = vim.fn.expand("<cword>"), paths = vim.fn.expand("%") } })
        end,
        desc = "Search & replace in file",
      },
      { "<leader>ss", function() require("grug-far").with_visual_selection() end, mode = "x", desc = "Search & replace selection" },
    },
    opts = {},
  },
  {
    "cshuaimin/ssr.nvim",
    keys = {
      { "<M-f>", function() require("ssr").open() end, mode = { "n", "x" }, desc = "Structural search & replace" },
      { "<leader>sr", function() require("ssr").open() end, mode = { "n", "x" }, desc = "Structural search & replace" },
    },
    opts = {
      keymaps = { close = "q", next_match = "n", prev_match = "N", replace_confirm = "<cr>", replace_all = "<leader><cr>" },
    },
  },
  {
    "folke/trouble.nvim",
    cmd = "Trouble",
    opts = {},
    keys = {
      { "<leader>xx", "<cmd>Trouble diagnostics toggle<cr>", desc = "Diagnostics (Trouble)" },
      { "<leader>xb", "<cmd>Trouble diagnostics toggle filter.buf=0<cr>", desc = "Buffer diagnostics (Trouble)" },
      { "<leader>xq", "<cmd>Trouble qflist toggle<cr>", desc = "Quickfix (Trouble)" },
    },
  },
  {
    "folke/todo-comments.nvim",
    event = { "BufReadPost", "BufNewFile" },
    dependencies = { "nvim-lua/plenary.nvim" },
    opts = {},
    keys = { { "<leader>ft", "<cmd>TodoTelescope<cr>", desc = "Find TODOs" } },
  },
}
