-- <C-h/j/k/l> across splits, and on into the next Zellij or tmux pane
local function go(key, way, tmux)
  return function()
    if not vim.env.ZELLIJ then return vim.cmd(tmux) end
    local win = vim.api.nvim_get_current_win()
    vim.cmd.wincmd(key)
    if win == vim.api.nvim_get_current_win() then vim.system({ "zellij", "action", "move-focus", way }) end
  end
end

return {
  { "tpope/vim-sleuth", event = { "BufReadPre", "BufNewFile" } }, -- detect indent
  { "kylechui/nvim-surround", event = "VeryLazy", opts = {} }, -- ys/ds/cs, dot-repeatable
  { "godlygeek/tabular", cmd = "Tabularize" },
  { "mbbill/undotree", keys = { { "<leader>ut", "<cmd>UndotreeToggle<CR>", desc = "Undo tree" } } },
  {
    "christoomey/vim-tmux-navigator", -- used when not in Zellij
    cmd = { "TmuxNavigateLeft", "TmuxNavigateDown", "TmuxNavigateUp", "TmuxNavigateRight" },
    keys = {
      { "<C-h>", go("h", "left", "TmuxNavigateLeft"), desc = "Window left" },
      { "<C-j>", go("j", "down", "TmuxNavigateDown"), desc = "Window down" },
      { "<C-k>", go("k", "up", "TmuxNavigateUp"), desc = "Window up" },
      { "<C-l>", go("l", "right", "TmuxNavigateRight"), desc = "Window right" },
    },
  },
  {
    "mg979/vim-visual-multi",
    branch = "master",
    keys = { { "<C-n>", mode = { "n", "x" }, desc = "Multi-cursor: find under" } },
    init = function()
      vim.g.VM_maps = { ["Find Under"] = "<C-n>" }
    end,
  },
}
