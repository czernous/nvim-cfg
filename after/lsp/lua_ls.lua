-- Merged on top of nvim-lspconfig's lua_ls defaults.
return {
  settings = {
    Lua = {
      workspace = { checkThirdParty = false },
      telemetry = { enable = false },
    },
  },
}
