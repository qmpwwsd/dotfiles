return {
  { "nvim-tree/nvim-web-devicons" },
  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts = { icons = { mappings = vim.g.have_nerd_font } },
  },
  {
    -- Input prompts (replaces the archived dressing.nvim), notifications,
    -- indent guides, split zoom and fast paths for huge files. The
    -- dashboard is in dashboard.lua.
    "folke/snacks.nvim",
    lazy = false,
    priority = 1000,
    opts = {
      bigfile = { enabled = true },
      quickfile = { enabled = true },
      input = { enabled = true },
      notifier = { enabled = true, timeout = 3000, style = "fancy" },
      indent = { enabled = true, animate = { enabled = false } },
    },
    keys = {
      { "<leader>s+", function() Snacks.zoom() end, desc = "Zoom split" },
      { "<leader>un", function() Snacks.notifier.hide() end, desc = "Dismiss notifications" },
      { "<leader>uN", function() Snacks.notifier.show_history() end, desc = "Notification history" },
    },
  },
  {
    "NvChad/nvim-colorizer.lua",
    ft = { "lua", "html", "vue", "javascript", "typescript", "javascriptreact", "typescriptreact", "svelte", "css", "scss" },
    opts = {
      filetypes = { "lua", "html", "vue", "javascript", "typescript", "javascriptreact", "typescriptreact", "svelte", "css", "scss" },
      user_default_options = { RRGGBBAA = true, tailwind = true },
    },
  },
}
