#!/usr/bin/env bash
# Neovim must keep secret files away from Copilot and out of its undo history.
set -euo pipefail
repo=$(cd "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d)
cat >"$tmp/check.lua" <<'LUA'
local dir = ...
vim.o.undofile, vim.o.undodir, vim.o.swapfile = true, dir .. "/undo", true
require("config.autocmds")
local spec = dofile(vim.env.NVIM_CONFIG .. "/lua/plugins/ai/copilot.lua")
local failed = false
local function check(name, secret)
  vim.cmd.edit(vim.fn.fnameescape(dir .. "/" .. name))
  local buf = vim.api.nvim_get_current_buf()
  local attach = spec.opts.should_attach(buf, vim.api.nvim_buf_get_name(buf))
  for what, ok in pairs({
    copilot = attach == not secret,
    undo = vim.bo[buf].undofile == not secret,
    swap = vim.bo[buf].swapfile == not secret,
  }) do
    if not ok then
      failed = true
      io.stderr:write(("FAIL %s: %s\n"):format(name, what))
    end
  end
end
for _, name in ipairs({
  ".env", ".env.local", "prod.env", ".envrc", "id.key", "cert.pem", "id_ed25519",
  "secrets.yaml", "secrets/app.yaml", "credentials.json", ".netrc", "New.KEY",
}) do check(name, true) end
for _, name in ipairs({ "main.go", "environment.ts", "keymaps.lua", "monkey.lua", "id_rsa.pub", "deploy.sh" }) do
  check(name, false)
end
-- A new file saved under a secret name
vim.cmd.enew()
vim.cmd.file(vim.fn.fnameescape(dir .. "/later.env"))
if vim.bo.undofile then failed = true; io.stderr:write("FAIL renamed buffer: undo\n") end
vim.cmd(failed and "cquit" or "qall!")
LUA
mkdir -p "$tmp/files/secrets"
export NVIM_CONFIG="$repo/home/dot_config/nvim"
nvim --clean --headless --cmd "set rtp^=$NVIM_CONFIG" \
  -c "lua local ok, err = pcall(loadfile('$tmp/check.lua'), '$tmp/files'); if not ok then io.stderr:write(tostring(err) .. '\n'); vim.cmd('cquit') end" </dev/null
echo "nvim-secrets: all checks passed"
