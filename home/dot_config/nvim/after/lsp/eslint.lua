-- Fix all auto-fixable ESLint problems on save (formatting itself is conform's).
return {
  on_attach = function(_, buf)
    vim.api.nvim_create_autocmd("BufWritePre", {
      buffer = buf,
      command = "silent! LspEslintFixAll",
    })
  end,
}
