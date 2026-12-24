-- nvim-treesitter `main` branch: it only installs parsers; highlighting and
-- indent are started per buffer below. Parsers compile with tree-sitter + gcc
-- from Nix (see ../../../../default.nix).
local parsers = {
  "bash", "comment", "css", "diff", "go", "html", "javascript", "jsdoc", "json",
  "lua", "luadoc", "markdown", "markdown_inline", "nix", "python", "query", "regex",
  "rust", "scss", "svelte", "toml", "tsx", "typescript", "vim", "vimdoc", "vue", "yaml",
}

local function start(buf, lang)
  if not pcall(vim.treesitter.start, buf, lang) then
    return false
  end
  vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
  return true
end

return {
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false, -- the main branch does not support lazy-loading
    build = ":TSUpdate",
    config = function()
      local ts = require("nvim-treesitter")
      ts.install(parsers)

      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("user_treesitter", { clear = true }),
        callback = function(args)
          local lang = vim.treesitter.language.get_lang(args.match)
          if not lang or start(args.buf, lang) then
            return
          end
          -- Missing parser: install it if nvim-treesitter knows it, then start.
          if vim.tbl_contains(ts.get_available(), lang) then
            ts.install(lang):await(function()
              vim.schedule(function()
                if vim.api.nvim_buf_is_valid(args.buf) then
                  start(args.buf, lang)
                end
              end)
            end)
          end
        end,
      })
    end,
  },
  {
    "nvim-treesitter/nvim-treesitter-textobjects",
    branch = "main",
    event = { "BufReadPost", "BufNewFile" },
    opts = { select = { lookahead = true }, move = { set_jumps = true } },
    config = function(_, opts)
      require("nvim-treesitter-textobjects").setup(opts)
      local map = vim.keymap.set

      local select = require("nvim-treesitter-textobjects.select")
      for keys, obj in pairs({
        af = "@function.outer",
        ["if"] = "@function.inner",
        ac = "@class.outer",
        ic = "@class.inner",
      }) do
        map({ "x", "o" }, keys, function()
          select.select_textobject(obj, "textobjects")
        end, { desc = "Select " .. obj })
      end

      local move = require("nvim-treesitter-textobjects.move")
      for keys, spec in pairs({
        ["]["] = { "goto_next_start", "@function.outer" },
        [")("] = { "goto_next_start", "@class.outer" },
        ["]]"] = { "goto_next_end", "@function.outer" },
        ["))"] = { "goto_next_end", "@class.outer" },
        ["[["] = { "goto_previous_start", "@function.outer" },
        ["(("] = { "goto_previous_start", "@class.outer" },
        ["[]"] = { "goto_previous_end", "@function.outer" },
        ["()"] = { "goto_previous_end", "@class.outer" },
      }) do
        map({ "n", "x", "o" }, keys, function()
          move[spec[1]](spec[2], "textobjects")
        end, { desc = spec[1]:gsub("_", " ") .. " " .. spec[2] })
      end

      local swap = require("nvim-treesitter-textobjects.swap")
      map("n", "<M-j>", function() swap.swap_next("@parameter.inner") end, { desc = "Swap with next parameter" })
      map("n", "<M-k>", function() swap.swap_previous("@parameter.inner") end, { desc = "Swap with previous parameter" })
    end,
  },
}
