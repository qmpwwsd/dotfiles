return {
  "folke/tokyonight.nvim",
  lazy = false,
  priority = 1000,
  opts = function()
    local transparent = true
    local c = {
      bg = "#052038",
      bg_dark = "#021829",
      bg_highlight = "#143652",
      bg_search = "#0A64AC",
      bg_visual = "#275378",
      fg = "#CBE0F0",
      fg_dark = "#B4D0E9",
      fg_gutter = "#627E97",
      border = "#547998",
    }
    return {
      style = "night",
      transparent = transparent,
      styles = {
        sidebars = transparent and "transparent" or "dark",
        floats = transparent and "transparent" or "dark",
        comments = { italic = true },
      },
      on_colors = function(colors)
        local none = transparent and colors.none
        colors.bg = c.bg
        colors.bg_dark = none or c.bg_dark
        colors.bg_float = none or c.bg_dark
        colors.bg_highlight = c.bg_highlight
        colors.bg_popup = c.bg_dark
        colors.bg_search = c.bg_search
        colors.bg_sidebar = none or c.bg_dark
        colors.bg_statusline = none or c.bg_dark
        colors.bg_visual = c.bg_visual
        colors.border = c.border
        colors.fg = c.fg
        colors.fg_dark = c.fg_dark
        colors.fg_float = c.fg
        colors.fg_gutter = c.fg_gutter
        colors.fg_sidebar = c.fg_dark
      end,
    }
  end,
  config = function(_, opts)
    require("tokyonight").setup(opts)
    vim.cmd.colorscheme("tokyonight")
  end,
}
