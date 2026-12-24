return {
  {
    "nvim-lualine/lualine.nvim",
    event = "VeryLazy",
    opts = function()
      local colors = {
        blue = "#65D1FF", green = "#3EFFD6", violet = "#FF61EF", yellow = "#FFDA7B",
        red = "#FF4A4A", fg = "#c3ccdc", bg = "#112638", inactive_bg = "#2c3043", gray = "#7f8796",
      }
      local function mode(color)
        return {
          a = { bg = color, fg = colors.bg, gui = "bold" },
          b = { bg = colors.bg, fg = colors.fg },
          c = { bg = colors.bg, fg = colors.fg },
        }
      end
      local lazy_status = require("lazy.status")
      return {
        options = {
          theme = {
            normal = mode(colors.blue),
            insert = mode(colors.green),
            visual = mode(colors.violet),
            command = mode(colors.yellow),
            replace = mode(colors.red),
            inactive = {
              a = { bg = colors.inactive_bg, fg = colors.gray, gui = "bold" },
              b = { bg = colors.inactive_bg, fg = colors.gray },
              c = { bg = colors.inactive_bg, fg = colors.gray },
            },
          },
          globalstatus = true,
        },
        sections = {
          lualine_x = {
            { lazy_status.updates, cond = lazy_status.has_updates, color = { fg = "#ff9e64" } },
            "lsp_status",
            "encoding",
            "fileformat",
            "filetype",
          },
        },
      }
    end,
  },
  {
    "akinsho/bufferline.nvim",
    event = "VeryLazy",
    opts = {
      options = {
        mode = "tabs",
        separator_style = "thin",
        show_buffer_close_icons = false,
        show_close_icon = false,
        always_show_bufferline = true,
        diagnostics = "nvim_lsp",
        indicator = { icon = "  ", style = "icon" },
      },
    },
  },
}
