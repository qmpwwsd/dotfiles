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
  vim.o.shadafile = ""
  vim.cmd.edit(vim.fn.fnameescape(name:sub(1, 1) == "/" and name or dir .. "/" .. name))
  local buf = vim.api.nvim_get_current_buf()
  local attach = spec.opts.should_attach(buf, vim.api.nvim_buf_get_name(buf))
  for what, ok in pairs({
    copilot = attach == not secret,
    undo = vim.bo[buf].undofile == not secret,
    swap = vim.bo[buf].swapfile == not secret,
    registers = (vim.o.shadafile == "NONE") == secret,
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
  "id_ed25519_work", ".ssh/github_work", "sops/age/keys.txt", "backup.age",
  -- sops decrypts into a temporary folder and keeps the file's name
  "/tmp/123456/dws.yaml", "/private/tmp/123/app.yaml", "/var/folders/xy/T/123/app.yaml",
}) do check(name, true) end
for _, name in ipairs({ "main.go", "environment.ts", "keymaps.lua", "monkey.lua", "id_rsa.pub", "deploy.sh", ".ssh/config", ".ssh/known_hosts", ".ssh/work.pub" }) do
  check(name, false)
end
-- A new file saved under a secret name
vim.cmd.enew()
vim.cmd.file(vim.fn.fnameescape(dir .. "/later.env"))
if vim.bo.undofile then failed = true; io.stderr:write("FAIL renamed buffer: undo\n") end
vim.cmd(failed and "cquit" or "qall!")
LUA
export NVIM_CONFIG="$repo/home/dot_config/nvim"
nvim --clean --headless --cmd "set rtp^=$NVIM_CONFIG" \
  -c "lua local ok, err = pcall(loadfile('$tmp/check.lua'), '/dotfiles-test'); if not ok then io.stderr:write(tostring(err) .. '\n'); vim.cmd('cquit') end" </dev/null
echo "nvim-secrets: all checks passed"
