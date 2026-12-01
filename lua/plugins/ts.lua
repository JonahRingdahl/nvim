-- Parsers and queries for the languages actually written here. `main` is the
-- 0.12-compatible rewrite: it installs parsers (needs the `tree-sitter` CLI,
-- see AGENTS.md) and ships queries, while highlighting itself is Neovim's.
local parsers = {
  "bash",
  "c_sharp",
  "json",
  "lua",
  "markdown",
  "rust",
  "toml",
  "vim",
  "vimdoc",
  "xml", -- csproj / sln / props
}

return {
  "nvim-treesitter/nvim-treesitter",
  branch = "main",
  lazy = false,
  build = ":TSUpdate",
  config = function()
    require("nvim-treesitter").install(parsers)

    vim.api.nvim_create_autocmd("FileType", {
      callback = function()
        -- start() throws when the filetype has no parser installed.
        pcall(vim.treesitter.start)
      end,
    })
  end,
}
