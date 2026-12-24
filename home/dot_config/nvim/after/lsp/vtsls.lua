-- TypeScript/JavaScript, and the TS side of Vue files through the Vue plugin
-- (vue_ls handles templates and forwards TS requests here).
local lang = {
  inlayHints = {
    parameterNames = { enabled = "all", suppressWhenArgumentMatchesName = false },
    parameterTypes = { enabled = true },
    variableTypes = { enabled = true },
    propertyDeclarationTypes = { enabled = true },
    functionLikeReturnTypes = { enabled = true },
    enumMemberValues = { enabled = true },
  },
  suggest = { completeFunctionCalls = true, autoImports = true },
  preferences = { importModuleSpecifier = "relative", includeCompletionsForImportStatements = true },
  updateImportsOnFileMove = { enabled = "always" },
}

return {
  filetypes = { "javascript", "javascriptreact", "typescript", "typescriptreact", "vue" },
  settings = {
    typescript = lang,
    javascript = lang,
    vtsls = {
      autoUseWorkspaceTsdk = true,
      tsserver = {
        globalPlugins = {
          {
            name = "@vue/typescript-plugin",
            location = vim.g.vue_language_server_path, -- set by Nix (programs.neovim.initLua)
            languages = { "vue" },
            configNamespace = "typescript",
            enableForWorkspaceTypeScriptVersions = true,
          },
        },
      },
    },
  },
}
