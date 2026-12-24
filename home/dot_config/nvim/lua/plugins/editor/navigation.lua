return {
  {
    "folke/flash.nvim",
    opts = { modes = { search = { enabled = false }, char = { enabled = false } } },
    keys = {
      { "s", mode = { "n", "x", "o" }, function() require("flash").jump() end, desc = "Flash" },
      { "S", mode = { "n", "x", "o" }, function() require("flash").treesitter() end, desc = "Flash treesitter" },
      { "r", mode = "o", function() require("flash").remote() end, desc = "Remote flash" },
      { "R", mode = { "o", "x" }, function() require("flash").treesitter_search() end, desc = "Treesitter search" },
      { "<c-s>", mode = "c", function() require("flash").toggle() end, desc = "Toggle flash search" },
    },
  },
  {
    "ThePrimeagen/harpoon",
    dependencies = { "nvim-lua/plenary.nvim" },
    keys = {
      { "<leader>hm", function() require("harpoon.mark").add_file() end, desc = "Harpoon: mark file" },
      { "<leader>hn", function() require("harpoon.ui").nav_next() end, desc = "Harpoon: next" },
      { "<leader>hp", function() require("harpoon.ui").nav_prev() end, desc = "Harpoon: previous" },
      { "<leader>ha", function() require("harpoon.ui").toggle_quick_menu() end, desc = "Harpoon: menu" },
    },
  },
  {
    -- Edit directories like buffers; replaces netrw (`nvim .`, `:e dir/`).
    "stevearc/oil.nvim",
    lazy = false, -- must be loaded to take over directory buffers
    opts = {
      columns = { "icon" },
      default_file_explorer = true,
      delete_to_trash = true,
      skip_confirm_for_simple_edits = true,
      view_options = {
        show_hidden = true,
        natural_order = true,
        is_always_hidden = function(name)
          return name == ".." or name == ".git"
        end,
      },
      win_options = { wrap = true },
    },
    keys = {
      { "pp", "<cmd>Oil<CR>", desc = "Open parent directory" },
      { "<leader>pp", function() require("oil").toggle_float() end, desc = "Parent directory (float)" },
    },
  },
  {
    "stevearc/aerial.nvim",
    cmd = "AerialToggle",
    keys = { { "<leader>ou", "<cmd>AerialToggle!<CR>", desc = "Code outline" } },
    opts = {
      backends = { "lsp", "treesitter" },
      layout = { max_width = 40, min_width = 20 },
      close_automatic_events = { "switch_buffer" },
      filter_kind = {
        "Class", "Constructor", "Enum", "Function", "Interface", "Module",
        "Method", "Struct", "Field", "Key", "Namespace", "Property",
      },
    },
  },
  {
    "abecodes/tabout.nvim",
    event = "InsertEnter",
    opts = { exclude = { "TelescopePrompt", "lazy", "mason", "oil" } },
  },
}
