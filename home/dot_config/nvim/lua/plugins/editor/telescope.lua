-- Pickers are required inside the key handlers, so telescope loads on first use.
local function builtin(name, opts)
  return function()
    require("telescope.builtin")[name](type(opts) == "function" and opts() or opts)
  end
end

return {
  "nvim-telescope/telescope.nvim",
  cmd = "Telescope",
  dependencies = {
    "nvim-lua/plenary.nvim",
    { "nvim-telescope/telescope-fzf-native.nvim", build = "make" },
    "nvim-telescope/telescope-ui-select.nvim",
  },
  keys = {
    { "<leader>ff", builtin("find_files"), desc = "Find files" },
    { "<leader>fh", builtin("help_tags"), desc = "Find help" },
    { "<leader>fk", builtin("keymaps"), desc = "Find keymaps" },
    { "<leader>fw", builtin("grep_string"), desc = "Find word under cursor" },
    { "<leader>fg", builtin("live_grep"), desc = "Find by grep" },
    { "<leader>fd", builtin("diagnostics"), desc = "Find diagnostics" },
    { "<leader>fr", builtin("oldfiles"), desc = "Find recent files" },
    { "<leader>fs", builtin("lsp_document_symbols"), desc = "Find symbols" },
    { "<leader><leader>", builtin("buffers"), desc = "Find buffers" },
    {
      "<leader>/",
      builtin("current_buffer_fuzzy_find", function()
        return require("telescope.themes").get_dropdown({ winblend = 10, previewer = false })
      end),
      desc = "Fuzzy find in buffer",
    },
    {
      "<leader>f/",
      builtin("live_grep", { grep_open_files = true, prompt_title = "Live Grep in Open Files" }),
      desc = "Grep open files",
    },
    {
      "<leader>fn",
      builtin("find_files", function()
        return { cwd = vim.fn.stdpath("config") }
      end),
      desc = "Find neovim config files",
    },
  },
  opts = function()
    return {
      defaults = {
        file_ignore_patterns = { "%.git/", "node_modules/", "target/", "%.yarn/" },
        prompt_prefix = "» ",
        selection_caret = " ",
        layout_strategy = "flex",
        path_display = { "smart" },
        dynamic_preview_title = true,
        wrap_results = true,
        sorting_strategy = "ascending",
        layout_config = {
          horizontal = { prompt_position = "top", preview_width = 0.5 },
        },
      },
      pickers = {
        find_files = { hidden = true },
        oldfiles = { cwd_only = true },
        buffers = { sort_mru = true, ignore_current_buffer = true },
      },
      extensions = {
        ["ui-select"] = { require("telescope.themes").get_dropdown() },
      },
    }
  end,
  config = function(_, opts)
    local telescope = require("telescope")
    telescope.setup(opts)
    pcall(telescope.load_extension, "fzf")
    telescope.load_extension("ui-select")
  end,
}
