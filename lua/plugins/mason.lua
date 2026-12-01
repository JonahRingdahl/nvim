-- Installs the external binaries the LSP/debug setup needs.
-- rust-analyzer comes from rustup (rustaceanvim), Roslyn from easy-dotnet's
-- own dotnet tool, so mason only manages these three.
return {
  "mason-org/mason.nvim",
  opts = {
    ensure_installed = {
      "lua_ls",     -- editing this config
      "codelldb",   -- Rust DAP adapter, used by rustaceanvim's configs
      "netcoredbg", -- .NET DAP adapter, used by easy-dotnet
    },
  },
}
