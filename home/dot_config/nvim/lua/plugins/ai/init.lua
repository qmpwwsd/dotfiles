-- AI chat, inline edits and actions (CodeCompanion). Copilot is the default
-- (signed in through copilot.lua: `:Copilot auth`); the local Ollama service
-- (services.ollama on 127.0.0.1:11434) works offline once a model is pulled,
-- e.g. `ollama pull qwen2.5-coder:7b`. Switch adapter in a chat with `ga`.
return {
  {
    "olimorris/codecompanion.nvim",
    dependencies = { "nvim-lua/plenary.nvim", "nvim-treesitter/nvim-treesitter" },
    cmd = { "CodeCompanion", "CodeCompanionChat", "CodeCompanionActions", "CodeCompanionCmd" },
    keys = {
      { "<leader>ac", "<cmd>CodeCompanionChat Toggle<cr>", mode = { "n", "x" }, desc = "AI chat" },
      { "<leader>ao", "<cmd>CodeCompanionChat adapter=ollama<cr>", mode = { "n", "x" }, desc = "AI chat (Ollama, local)" },
      { "<leader>aa", "<cmd>CodeCompanionActions<cr>", mode = { "n", "x" }, desc = "AI actions" },
      { "<leader>ai", ":CodeCompanion ", mode = { "n", "x" }, desc = "AI inline edit" },
      { "<leader>ad", "<cmd>CodeCompanionChat Add<cr>", mode = "x", desc = "Add selection to AI chat" },
      { "<leader>ae", "<cmd>CodeCompanion /explain<cr>", mode = "x", desc = "AI explain selection" },
    },
    opts = {
      interactions = {
        chat = { adapter = "copilot" },
        inline = { adapter = "copilot" },
        cmd = { adapter = "copilot" },
      },
      adapters = {
        http = {
          ollama = function()
            return require("codecompanion.adapters").extend("ollama", {
              env = { url = "http://127.0.0.1:11434" },
            })
          end,
        },
      },
      display = { chat = { window = { layout = "vertical", position = "right", width = 0.4 } } },
    },
  },
}
