-- Which files hold secrets. Copilot never sees them (plugins/ai/copilot.lua)
-- and Neovim keeps no undo history or swap file for them (config/autocmds.lua).
local M = {}

local names = {
  "^%.env", -- .env, .env.local, .envrc
  "%.env$",
  "%.key$",
  "%.pem$",
  "%.p12$",
  "%.pfx$",
  "%.kdbx$",
  "^id_%w+$", -- ssh keys, not their .pub files
  "^secrets?%.",
  "^credentials",
  "^%.netrc$",
  "^%.npmrc$",
  "^%.pgpass$",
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
  return path:match("/secrets?/") ~= nil
end

return M
