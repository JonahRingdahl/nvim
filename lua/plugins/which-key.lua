-- Keymap hints: shows a popup of available mappings as you type the leader.
return {
  "folke/which-key.nvim",
  -- VeryLazy (not a keymap trigger) so the automatic <leader> triggers exist
  -- before you press anything.
  event = "VeryLazy",
  opts = {
    preset = "modern",
    -- Keep the wait short: this delay is pure input latency on <leader>.
    delay = 50,
    win = {
      border = "rounded",
      padding = { 1, 2 },
      wo = { winblend = 10 },
    },
    spec = {
      -- Window management reuses the <C-w> defaults, so no new mapping needed.
      { "<leader>w", proxy = "<c-w>", group = "windows" },
      { "<leader>f", group = "find" },
      { "<leader>g", group = "git" },
      { "<leader>a", group = "agentic" },
      { "<leader>s", group = "split" },
      { "<leader>t", group = "terminal" },
      { "<leader>d", group = "debug" },
      { "<leader>q", group = "quit" },
      { "<leader>c", group = "code action / rename / inlay hints" },
    },
  },
  keys = {
    {
      "<leader>?",
      function()
        require("which-key").show({ global = false })
      end,
      desc = "Buffer local keymaps (which-key)",
    },
  },
}
