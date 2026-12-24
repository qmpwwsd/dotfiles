-- Tests (neotest): run the nearest test, the file or the whole suite, with
-- results inline and in a summary tree. Vitest/Jest, pytest, Go and Rust
-- (cargo-nextest from Nix). <leader>Td debugs the nearest test with nvim-dap.
local function neotest(fn)
  return function(...) fn(require("neotest"), ...) end
end

return {
  {
    "nvim-neotest/neotest",
    dependencies = {
      "nvim-neotest/nvim-nio",
      "nvim-lua/plenary.nvim",
      "nvim-treesitter/nvim-treesitter",
      "marilari88/neotest-vitest",
      "nvim-neotest/neotest-jest",
      "nvim-neotest/neotest-python",
      "fredrikaverpil/neotest-golang",
      "rouge8/neotest-rust",
    },
    keys = {
      { "<leader>T", "", desc = "+test" },
      { "<leader>Tt", neotest(function(n) n.run.run() end), desc = "Run nearest" },
      { "<leader>Tf", neotest(function(n) n.run.run(vim.fn.expand("%")) end), desc = "Run file" },
      { "<leader>Ta", neotest(function(n) n.run.run(vim.uv.cwd()) end), desc = "Run all" },
      { "<leader>Tl", neotest(function(n) n.run.run_last() end), desc = "Run last" },
      { "<leader>Td", neotest(function(n) n.run.run({ strategy = "dap" }) end), desc = "Debug nearest" },
      { "<leader>TS", neotest(function(n) n.run.stop() end), desc = "Stop" },
      { "<leader>Ts", neotest(function(n) n.summary.toggle() end), desc = "Summary" },
      { "<leader>To", neotest(function(n) n.output.open({ enter = true, auto_close = true }) end), desc = "Output" },
      { "<leader>TO", neotest(function(n) n.output_panel.toggle() end), desc = "Output panel" },
      { "<leader>Tw", neotest(function(n) n.watch.toggle(vim.fn.expand("%")) end), desc = "Watch file" },
      { "]t", neotest(function(n) n.jump.next({ status = "failed" }) end), desc = "Next failed test" },
      { "[t", neotest(function(n) n.jump.prev({ status = "failed" }) end), desc = "Previous failed test" },
    },
    config = function()
      require("neotest").setup({
        adapters = {
          require("neotest-vitest"),
          require("neotest-jest")({ jestCommand = "npx jest" }),
          require("neotest-python")({ runner = "pytest" }),
          require("neotest-golang")({}),
          require("neotest-rust"),
        },
        status = { virtual_text = true },
        output = { open_on_run = false },
        quickfix = { open = false },
      })
    end,
  },
}
