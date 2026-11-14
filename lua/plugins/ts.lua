return {
  "nvim-treesitter/nvim-treesitter",
  branch = "master",
  build = ":TSUpdate",
  event = { "BufReadPost", "BufNewFile" },
  init = function()
    -- `master` is frozen and predates Neovim 0.12's capture shape, so its
    -- markdown injections query uses legacy directives that throw while
    -- parsing code fences and inline content. Prefer the compatible query
    -- bundled with Neovim by setting it before any markdown buffer loads.
    local bundled = vim.env.VIMRUNTIME .. "/queries/markdown/injections.scm"
    local file = io.open(bundled, "r")
    if file then
      vim.treesitter.query.set("markdown", "injections", file:read("*a"))
      file:close()
    end
  end,
  opts = {
    ensure_installed = {
      "lua",
      "vim",
      "vimdoc",
      "bash",
      "python",
      "javascript",
      "html",
      "css",
      "json",
      "c",
      "cpp",
      "c_sharp",
      "odin",
      "rust",
      "markdown",
    },
    highlight = {
      enable = true,
    },
    indent = {
      enable = true,
    },
  },
  config = function(_, opts)
    require("nvim-treesitter.configs").setup(opts)
  end,
}
