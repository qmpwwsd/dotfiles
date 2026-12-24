-- Sessions per directory (and git branch): buffers, windows and tabs are saved
-- on quit; restore them from the dashboard (s) or with <leader>qs.
return {
  {
    "folke/persistence.nvim",
    event = "BufReadPre",
    opts = { branch = true },
    keys = {
      { "<leader>qs", function() require("persistence").load() end, desc = "Restore session (this dir)" },
      { "<leader>qS", function() require("persistence").select() end, desc = "Pick a session" },
      { "<leader>ql", function() require("persistence").load({ last = true }) end, desc = "Restore last session" },
      { "<leader>qx", function() require("persistence").stop() end, desc = "Don't save this session" },
    },
  },
}
