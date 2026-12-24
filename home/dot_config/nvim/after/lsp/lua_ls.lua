return {
  settings = {
    Lua = {
      runtime = { version = "LuaJIT" },
      diagnostics = { globals = { "vim", "hl", "cx", "ui", "ya", "Status" } }, -- neovim, hyprland, yazi
      workspace = { checkThirdParty = false },
      hint = { enable = true },
      telemetry = { enable = false },
    },
  },
}
