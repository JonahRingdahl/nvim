-- Server definitions (cmd/filetypes/init_options) for the native vim.lsp.config
-- API. No setup() call: only its runtime `lsp/` directory is needed, so the
-- servers listed in lua/config/lsp.lua can be enabled by name.
return {
  "neovim/nvim-lspconfig",
  lazy = false,
}
