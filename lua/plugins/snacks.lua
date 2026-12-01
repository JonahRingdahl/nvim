return {
  "folke/snacks.nvim",
  priority = 1000,
  lazy = false,
  opts = {
    picker = {
      ui_select = true,
      layout = {
        preset = function()
          return vim.o.columns >= 120 and "default" or "vertical"
        end,
      },
    },
    -- Performance guard: strips heavy features from huge files.
    bigfile = { enabled = true },
    explorer = { enabled = true },
    indent = { enabled = true },
    -- Signs/numbers/folds column; replaces the plain 'statuscolumn'.
    statuscolumn = { enabled = true },
    notifier = { enabled = true },
    dashboard = { enabled = true },
    -- Highlight other references to the symbol under the cursor. Normal mode
    -- only: Snacks also runs it in insert mode, and a documentHighlight
    -- request per cursor move is the per-keystroke LSP work we just removed.
    words = { enabled = true, modes = { "n" } },
  },
  keys = {
    {
      "<leader>e",
      function()
        require("snacks").explorer()
      end,
      desc = "File explorer",
    },
    {
      "<leader>ff",
      function()
        require("snacks").picker.files()
      end,
      desc = "Snacks find files",
    },
    {
      "<leader>fg",
      function()
        require("snacks").picker.grep()
      end,
      desc = "Snacks live grep",
    },
    {
      "<leader>fs",
      function()
        require("snacks").picker.grep_word()
      end,
      desc = "Snacks grep word",
      mode = { "n", "x" },
    },
    {
      "<leader>fb",
      function()
        require("snacks").picker.buffers()
      end,
      desc = "Snacks buffers",
    },
    {
      "<leader>fr",
      function()
        require("snacks").picker.recent()
      end,
      desc = "Snacks recent",
    },
    {
      "<leader>fp",
      function()
        require("snacks").picker.projects()
      end,
      desc = "Snacks projects",
    },
    {
      "<leader>fd",
      function()
        require("snacks").picker.diagnostics()
      end,
      desc = "Snacks diagnostics",
    },
    {
      "<leader>fo",
      function()
        require("snacks").picker.lsp_symbols()
      end,
      desc = "Symbols in buffer",
    },
    {
      "<leader>fS",
      function()
        require("snacks").picker.lsp_workspace_symbols()
      end,
      desc = "Symbols in workspace",
    },
    {
      "<leader>gg",
      function()
        require("snacks").picker.git_status()
      end,
      desc = "Git status",
    },
    {
      "<leader>gl",
      function()
        require("snacks").picker.git_log()
      end,
      desc = "Git log",
    },
    {
      "<leader>gd",
      function()
        require("snacks").picker.git_diff()
      end,
      desc = "Git diff (buffer)",
    },
    {
      "<leader>n",
      function()
        require("snacks").notifier.show_history()
      end,
      desc = "Notification history",
    },
  },
}
