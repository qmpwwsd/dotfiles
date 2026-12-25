-- General keymaps. Plugin keymaps live in their specs (lazy-loaded on use),
-- LSP keymaps in lua/plugins/lsp/init.lua (buffer-local on attach).
local map = vim.keymap.set

-- Use Vim motions
for _, key in ipairs({ "<left>", "<right>", "<up>", "<down>" }) do
  map("n", key, "<cmd>echo 'Use vim motion!'<CR>")
end

map("n", "<Esc>", "<cmd>nohlsearch<CR>", { desc = "Clear search highlight" })
map("i", "jj", "<Esc>", { desc = "Exit insert mode" })
map("n", "<C-a>", "gg<S-v>G", { desc = "Select all" })
map("t", "<Esc><Esc>", "<C-\\><C-n>", { desc = "Exit terminal mode" })

-- Windows (<C-h/j/k/l> also crosses Zellij and tmux panes, see plugins/editor/utils.lua)
map("n", "<C-w><left>", "<C-w><", { desc = "Narrower window" })
map("n", "<C-w><right>", "<C-w>>", { desc = "Wider window" })
map("n", "<C-w><up>", "<C-w>+", { desc = "Taller window" })
map("n", "<C-w><down>", "<C-w>-", { desc = "Shorter window" })
map("n", "<leader>sv", "<C-w>s", { desc = "Split below" })
map("n", "<leader>sh", "<C-w>v", { desc = "Split right" })
map("n", "<leader>se", "<C-w>=", { desc = "Equalize splits" })
map("n", "<leader>sx", "<cmd>close<CR>", { desc = "Close split" })

-- Tabs
map("n", "te", ":tabedit ", { desc = "Edit file in new tab" })
map("n", "<tab>", "<cmd>tabnext<CR>", { desc = "Next tab" })
map("n", "<S-tab>", "<cmd>tabprev<CR>", { desc = "Previous tab" })
map("n", "<leader>to", "<cmd>tabnew<CR>", { desc = "New tab" })
map("n", "<leader>tx", "<cmd>tabclose<CR>", { desc = "Close tab" })
map("n", "<leader>tn", "<cmd>tabn<CR>", { desc = "Next tab" })
map("n", "<leader>tp", "<cmd>tabp<CR>", { desc = "Previous tab" })
map("n", "<leader>tf", "<cmd>tabnew %<CR>", { desc = "Buffer in new tab" })

-- Quickfix / diagnostics
map("n", "]q", "<cmd>cnext<CR>zz", { desc = "Next quickfix item" })
map("n", "[q", "<cmd>cprev<CR>zz", { desc = "Previous quickfix item" })
map("n", "<leader>e", vim.diagnostic.open_float, { desc = "Line diagnostics" })
map("n", "<leader>qd", vim.diagnostic.setloclist, { desc = "Diagnostics to loclist" })

-- Live server in a split
map("n", "<leader>ls", "<cmd>split | term live-server<CR>", { desc = "Live server" })
