-- Which files hold secrets. Copilot never sees them (plugins/ai/copilot.lua)
-- and Neovim keeps no undo history, swap file or registers for them
-- (config/autocmds.lua).
local M = {}

local names = {
  "^%.env", -- .env, .env.local, .envrc
  "%.env$",
  "%.key$",
  "%.pem$",
  "%.p12$",
  "%.pfx$",
  "%.kdbx$",
  "%.age$",
  "^id_[%w_-]+$", -- ssh keys, not their .pub files
  "^secrets?%.",
  "^credentials",
  "^%.netrc$",
  "^%.npmrc$",
  "^%.pgpass$",
}

local folders = {
  "/secrets?/",
  "/sops/age/",
  -- sops and other tools decrypt into temporary folders
  "^/tmp/",
  "^/private/tmp/",
  "^/var/folders/",
  "^/private/var/folders/",
  "^/dev/shm/",
  "^/run/user/",
}

---@param path string
---@return boolean
function M.is_secret(path)
  path = path:lower()
  local name = vim.fs.basename(path)
  for _, pattern in ipairs(names) do
    if name:match(pattern) then
      return true
    end
  end
  for _, pattern in ipairs(folders) do
    if path:match(pattern) then
      return true
    end
  end
  local public = name:match("%.pub$") or name == "config" or name:match("^known_hosts") or name == "authorized_keys"
  return path:match("/%.ssh/") ~= nil and not public
end

return M
