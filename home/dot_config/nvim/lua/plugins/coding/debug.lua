-- Debugging (DAP). Adapters come from Nix (../../../../default.nix): delve for
-- Go, debugpy for Python, js-debug for JS/TS, lldb-dap for Rust/C/C++.
-- A project's .vscode/launch.json is read too.

local function dap_keys()
  local function dap(fn, ...)
    local args = { ... }
    return function() require("dap")[fn](unpack(args)) end
  end
  return {
    { "<leader>db", dap("toggle_breakpoint"), desc = "Toggle breakpoint" },
    {
      "<leader>dB",
      function() require("dap").set_breakpoint(vim.fn.input("Condition: ")) end,
      desc = "Conditional breakpoint",
    },
    { "<leader>dl", function() require("dap").set_breakpoint(nil, nil, vim.fn.input("Log: ")) end, desc = "Logpoint" },
    { "<leader>dc", dap("continue"), desc = "Start / continue" },
    { "<leader>dC", dap("run_to_cursor"), desc = "Run to cursor" },
    { "<leader>di", dap("step_into"), desc = "Step into" },
    { "<leader>do", dap("step_over"), desc = "Step over" },
    { "<leader>dO", dap("step_out"), desc = "Step out" },
    { "<leader>dr", dap("restart"), desc = "Restart" },
    { "<leader>dt", dap("terminate"), desc = "Terminate" },
    { "<leader>dL", dap("run_last"), desc = "Run last" },
    { "<leader>dx", dap("clear_breakpoints"), desc = "Clear breakpoints" },
    { "<leader>du", "<cmd>DapViewToggle<cr>", desc = "Debug view" },
    { "<leader>dw", "<cmd>DapViewWatch<cr>", mode = { "n", "x" }, desc = "Watch expression" },
    { "<leader>de", function() require("dap.ui.widgets").hover() end, mode = { "n", "x" }, desc = "Evaluate" },
    { "<F5>", dap("continue"), desc = "Debug: continue" },
    { "<F10>", dap("step_over"), desc = "Debug: step over" },
    { "<F11>", dap("step_into"), desc = "Debug: step into" },
    { "<F12>", dap("step_out"), desc = "Debug: step out" },
  }
end

local function setup_adapters(dap)
  -- Go
  dap.adapters.go = {
    type = "server",
    port = "${port}",
    executable = { command = "dlv", args = { "dap", "-l", "127.0.0.1:${port}" } },
  }
  dap.configurations.go = {
    { type = "go", name = "Debug file", request = "launch", program = "${file}" },
    { type = "go", name = "Debug package", request = "launch", program = "${fileDirname}" },
    { type = "go", name = "Debug test (package)", request = "launch", mode = "test", program = "${fileDirname}" },
    { type = "go", name = "Attach to process", request = "attach", mode = "local", processId = "${command:pickProcess}" },
  }

  -- Python: the adapter runs from Nix; the program uses the project's
  -- interpreter (an active venv / .venv, else python3 on PATH).
  dap.adapters.python = function(cb, config)
    if config.request == "attach" then
      local conn = config.connect or {}
      cb({ type = "server", host = conn.host or "127.0.0.1", port = conn.port or 5678 })
    else
      cb({ type = "executable", command = vim.g.debugpy_python or "python3", args = { "-m", "debugpy.adapter" } })
    end
  end
  local function python()
    local venv = vim.env.VIRTUAL_ENV or (vim.fn.isdirectory(".venv") == 1 and vim.fn.getcwd() .. "/.venv")
    return venv and venv .. "/bin/python" or "python3"
  end
  dap.configurations.python = {
    { type = "python", name = "Debug file", request = "launch", program = "${file}", pythonPath = python, console = "integratedTerminal" },
    { type = "python", name = "Debug module", request = "launch", module = function() return vim.fn.input("Module: ") end, pythonPath = python },
    { type = "python", name = "Attach (127.0.0.1:5678)", request = "attach", connect = { host = "127.0.0.1", port = 5678 } },
  }

  -- JavaScript / TypeScript (Node). Browsers: attach via launch.json.
  for _, name in ipairs({ "pwa-node", "node" }) do
    dap.adapters[name] = {
      type = "server",
      host = "127.0.0.1",
      port = "${port}",
      executable = { command = "js-debug", args = { "${port}", "127.0.0.1" } },
    }
  end
  local js = {
    { type = "pwa-node", name = "Debug file", request = "launch", program = "${file}", cwd = "${workspaceFolder}", sourceMaps = true },
    { type = "pwa-node", name = "Attach to process", request = "attach", processId = "${command:pickProcess}", cwd = "${workspaceFolder}" },
  }
  for _, ft in ipairs({ "javascript", "typescript", "javascriptreact", "typescriptreact" }) do
    dap.configurations[ft] = js
  end

  -- Rust / C / C++
  dap.adapters.lldb = { type = "executable", command = "lldb-dap", name = "lldb" }
  local native = {
    {
      type = "lldb",
      name = "Debug executable",
      request = "launch",
      program = function()
        return vim.fn.input("Executable: ", vim.fn.getcwd() .. "/target/debug/", "file")
      end,
      cwd = "${workspaceFolder}",
      stopOnEntry = false,
    },
    { type = "lldb", name = "Attach to process", request = "attach", pid = "${command:pickProcess}" },
  }
  dap.configurations.rust = native
  dap.configurations.c = native
  dap.configurations.cpp = native
end

return {
  {
    "mfussenegger/nvim-dap",
    dependencies = {
      -- Scopes, watches, breakpoints, threads and the REPL in one split
      {
        "igorlfs/nvim-dap-view",
        -- Opens when a session starts, closes when it ends
        opts = { auto_toggle = true, winbar = { controls = { enabled = true } } },
      },
      -- Variable values shown inline while stopped
      { "theHamsta/nvim-dap-virtual-text", opts = { virt_text_pos = "eol" } },
    },
    keys = dap_keys,
    config = function()
      local dap = require("dap")
      setup_adapters(dap)

      for name, sign in pairs({
        Breakpoint = { "", "DiagnosticError" },
        BreakpointCondition = { "", "DiagnosticWarn" },
        LogPoint = { "", "DiagnosticInfo" },
        Stopped = { "", "DiagnosticOk", "Visual" },
        BreakpointRejected = { "", "DiagnosticHint" },
      }) do
        vim.fn.sign_define("Dap" .. name, { text = sign[1], texthl = sign[2], linehl = sign[3], numhl = sign[3] })
      end
    end,
  },
}
