-- GitHub Copilot: inline ghost-text suggestions as you type, like VS Code.
-- First run: :Copilot auth (GitHub account with Copilot, the Free plan works).
--   Alt+l accept   Alt+w accept word   Alt+j accept line
--   Alt+] / Alt+[  next / previous suggestion   Ctrl+]  dismiss
--   <leader>ap     panel with several suggestions   <leader>at  on / off
-- Suggestions hide while the blink.cmp menu is open, so Tab/Enter stay blink's.
return {
  "zbirenbaum/copilot.lua",
  cmd = "Copilot",
  event = "InsertEnter",
  keys = {
    { "<leader>ap", function() require("copilot.panel").open({}) end, desc = "Copilot panel" },
    { "<leader>at", function() require("copilot.suggestion").toggle_auto_trigger() end, desc = "Copilot on / off" },
  },
  opts = {
    -- Server from nixpkgs (nvim extraPackages): the binary copilot.lua
    -- downloads is linked for other distros and cannot start on NixOS.
    server = { type = "binary", custom_server_filepath = "copilot-language-server" },
    suggestion = {
      enabled = true,
      auto_trigger = true,
      debounce = 75,
      keymap = {
        accept = "<M-l>",
        accept_word = "<M-w>",
        accept_line = "<M-j>",
        next = "<M-]>",
        prev = "<M-[>",
        dismiss = "<C-]>",
      },
    },
    panel = { enabled = true, layout = { position = "right", ratio = 0.4 } },
    filetypes = {
      markdown = true,
      yaml = true,
      gitcommit = true,
      help = false,
      ["."] = false,
    },
    -- Never send secrets, whatever type Neovim gives the file
    should_attach = function(buf, name)
      return vim.bo[buf].buflisted and vim.bo[buf].buftype == "" and not require("config.secrets").is_secret(name)
    end,
  },
  config = function(_, opts)
    require("copilot").setup(opts)
    -- Hide ghost text while the completion menu is open
    vim.api.nvim_create_autocmd("User", {
      pattern = "BlinkCmpMenuOpen",
      callback = function() vim.b.copilot_suggestion_hidden = true end,
    })
    vim.api.nvim_create_autocmd("User", {
      pattern = "BlinkCmpMenuClose",
      callback = function() vim.b.copilot_suggestion_hidden = false end,
    })
  end,
}
