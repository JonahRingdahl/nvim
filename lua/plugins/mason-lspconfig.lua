return {
  "mason-org/mason-lspconfig.nvim",
  dependencies = {
    { "mason-org/mason.nvim", opts = {} },
    "neovim/nvim-lspconfig",
  },
  opts = {
    ensure_installed = {
      "html",
      "cssls",
      "ts_ls",
      "ols",
      "zls",
      "clangd",
      "lua_ls",
    },
    automatic_enable = {
      -- Servers owned by another plugin. Enabling these starts a second client
      -- that fights the real one.
      -- rust_analyzer: rustaceanvim manages it.
      -- csharp_ls: easy-dotnet ships Roslyn for C#/F#.
      exclude = { "rust_analyzer", "csharp_ls" },
    },
  },
}

