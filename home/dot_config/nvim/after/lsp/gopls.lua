return {
  settings = {
    gopls = {
      analyses = { unusedparams = true },
      staticcheck = true,
      hints = { parameterNames = true, assignVariableTypes = true },
    },
  },
}
