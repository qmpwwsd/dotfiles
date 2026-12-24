-- Markdown rendered in the buffer (headings, tables, checkboxes, code blocks);
-- the raw text shows on the cursor line. Also renders CodeCompanion chats.
return {
  {
    "MeanderingProgrammer/render-markdown.nvim",
    ft = { "markdown", "codecompanion" },
    dependencies = { "nvim-treesitter/nvim-treesitter", "nvim-tree/nvim-web-devicons" },
    keys = { { "<leader>um", "<cmd>RenderMarkdown toggle<cr>", desc = "Toggle markdown rendering" } },
    opts = {
      file_types = { "markdown", "codecompanion" },
      completions = { blink = { enabled = true } },
      code = { sign = false, width = "block", right_pad = 1 },
      heading = { sign = false },
    },
  },
}
