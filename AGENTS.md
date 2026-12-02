# AGENTS.md

This repository is a Neovim configuration using Lua and the lazy.nvim plugin manager. It is scoped to **Rust and .NET development**: language support comes from `rustaceanvim` and `easy-dotnet.nvim`, one picker (snacks) is used throughout, and the only AI surface is an on-demand ACP chat (agentic.nvim) — no inline completion.

Target: **Neovim 0.12.5** on Linux/Wayland, with `mapleader = " "` and `maplocalleader = "\\"`.

## Project Structure

```
.
├── init.lua                 # Entry point: PATH fix, ui2, then config.* requires
├── lazy-lock.json           # Plugin lockfile (gitignored)
├── after/
│   └── ftplugin/rust.lua    # Rust buffer-local keymaps (guarded on :RustLsp)
└── lua/
    ├── config/              # Loaded directly by init.lua
    │   ├── lazy.lua         # Bootstrap + lazy.nvim setup
    │   ├── options.lua      # Basic editor options
    │   ├── keys.lua         # Keybindings not owned by a plugin
    │   ├── lsp.lua          # vim.lsp.config + LspAttach keymaps
    │   └── diagnostics.lua  # vim.diagnostic.config
    └── plugins/             # lazy.nvim specs, auto-imported by lua/config/lazy.lua
        ├── agentic.lua      # ACP chat via `opencode acp`, on-demand only
        ├── autopair.lua     # Auto bracket pairing
        ├── blink.lua        # Completion engine
        ├── cyberdream.lua   # Color scheme
        ├── dap.lua          # nvim-dap + dap-ui, adapters, keys
        ├── easy-dotnet.lua  # C#/F# LSP, DAP, test runner, solution tree
        ├── gitsigns.lua     # Git integration
        ├── lspconfig.lua    # nvim-lspconfig, server definitions only
        ├── lualine.lua      # Status line
        ├── mason.lua        # Installs lua_ls, codelldb, netcoredbg
        ├── rustaceanvim.lua # rust-analyzer (owns the Rust client)
        ├── snacks.lua       # snacks.nvim (picker, explorer, indent, statuscolumn, ...)
        ├── ts.lua           # nvim-treesitter (branch = "main")
        └── which-key.lua    # Keymap hint popup on <leader>
```

Two plugins are owned elsewhere and must not be configured again: `rust_analyzer` (rustaceanvim) and C# Roslyn (easy-dotnet). `nvim-lspconfig` is a plain dependency that only supplies server definitions on the runtimepath; `config/lsp.lua` enables `lua_ls` by name.

## Build/Lint/Test Commands

No build system. Validation happens on Neovim startup.

- **Load config**: `nvim`
- **Plugin management**: `:Lazy`
- **Sync**: `nvim --headless -c 'Lazy! sync' -c 'qa'`
- **Treesitter parsers**: `:TSUpdate` (or `require("nvim-treesitter").install({ ... })`)
- **Health**: `:checkhealth` (or `:checkhealth snacks`, `:checkhealth lsp`, ...)

### Verifying a change headlessly

`--headless` is fine for most checks.

- `--headless` sets `loadplugins=false`, so ftplugin-driven plugins (rustaceanvim, easy-dotnet) only load with `--cmd 'set loadplugins'`. Without it you will see no LSP clients for Rust/C# and draw the wrong conclusion.
- `:checkhealth snacks` may report `` `vim.ui.select` is not set to `Snacks.picker.select` ``. snacks loads the picker on the `UIEnter` autocmd, which does not fire in headless. Run health after `UIEnter` (from a `VimEnter` autocmd + `vim.schedule`) to see the real result.
- Anything gated on `Insert`/`BufRead` events (blink, gitsigns, treesitter, autopairs) may not have loaded yet. Force them with `require("lazy").load({ plugins = { "<name>" } })` before `require`-ing.

### Single File Testing

1. Start Neovim: `nvim`
2. Reload a config file: `:lua dofile('lua/config/options.lua')`
3. Confirm: `:lua print("ok")`

## Code Style Guidelines

### General Lua Style
- 2 spaces for indentation, `expandtab`, `smartindent` (see `options.lua`)
- Lua 5.1 / LuaJIT compatible syntax

### Module Structure
Plugin spec:
```lua
return {
    "plugin-author/plugin-name",
    opts = { ... },          -- preferred; lazy calls setup() for you
    config = function(_, opts) -- use when the plugin has no setup(), or to key off opts
        ...
    end,
}
```

Config module:
```lua
vim.opt.some_option = true
vim.keymap.set("n", "<leader>key", function() end, { desc = "Description" })
```

### Naming Conventions
- **Files**: lowercase with hyphens (`easy-dotnet.lua`)
- **Locals/functions**: `snake_case`
- **Options**: `vim.opt.option_name = value`

### Plugin Configuration Patterns
- Prefer `opts = {}` over `config = function() ... require(...) end`; lazy.nvim calls the plugin's `setup()` for you
- Declare `dependencies` explicitly
- Repo names matter: mason is `mason-org/*`
- Do not add a spec for something that is only a dependency; list it in the dependent spec instead

### Keybinding Conventions
- `<leader>` for custom mappings, always with `desc` for which-key
- Plugin-owned keys live in that plugin's `keys` table, not in `config/keys.lua`
- `config/keys.lua` only holds keys with no plugin owner; comment it when a key deliberately moves to a plugin

Current keymap surface:

| Group | Keys |
| --- | --- |
| Find (snacks) | `<leader>ff` files, `fg` live grep, `fs` grep word, `fb` buffers, `fr` recent, `fp` projects, `fd` diagnostics, `fo` buffer symbols, `fS` workspace symbols |
| Explorer | `<leader>e` file explorer (`nvim .` opens it too) |
| Git | `<leader>gg` status, `gl` log, `gd` diff |
| Notifications | `<leader>n` history |
| Windows | `<leader>sv` split right, `sh` split below, `h/j/k/l` navigate, `q` close pane, `Q` quit |
| Terminal | `<leader><Return>` new pane, `<Esc>` in terminal-mode |
| Debugging | `<F5>` continue, `<F10>` over, `<F11>` into, `<F12>` out, `<leader>b` breakpoint, `<leader>dr` REPL |
| LSP goto | `gd` definition, `gD` declaration, `gr` references, `gi` implementation, `K` hover, `<C-k>` signature help |
| LSP code | `<leader>ca` code action, `<leader>cr` rename, `<leader>ci` toggle inlay hints |
| .NET | `<C-p>` run profile |
| Agentic | `<leader>aa` toggle chat, `ac` add file/selection, `an` new session |
| Hints | `<leader>?` buffer-local keymaps |

### Current Plugin Ecosystem
- **Find**: `snacks.nvim` picker only; it also provides `vim.ui.select` and is easy-dotnet's configured picker. Modules enabled in `snacks.lua`: `picker`, `explorer`, `bigfile`, `indent`, `statuscolumn`, `notifier`, `dashboard`, `words`.
- **snacks caveat**: passing a module table in `opts` is what enables that module; unlisted modules stay off (`Snacks.setup` only flips `enabled` for keys present in `opts`). `words` is pinned to normal mode on purpose: its defaults also run `documentHighlight` on `CursorMovedI`.
- **AI**: `agentic.nvim` is an ACP chat UI only; it starts sessions through `opencode acp` when you toggle it. No inline completion and no per-keystroke AI hooks.
- **Completion**: `blink.cmp` (LSP, path, snippets, buffer)
- **LSP**: native `vim.lsp.config`; `lua_ls` for this config, `rust-analyzer` via `rustaceanvim`, Roslyn via `easy-dotnet`
- **Debugging**: `nvim-dap` + `nvim-dap-ui`; adapters (`codelldb`, `netcoredbg`) are registered by hand in `dap.lua`, launch configs come from rustaceanvim / easy-dotnet
- **Git**: `gitsigns.nvim`
- **UI**: `lualine.nvim` (cyberdream theme), `cyberdream.nvim`, built-in `vim._core.ui2` for messages/cmdline
- **Utilities**: `nvim-autopairs`
- **Syntax**: `nvim-treesitter` on `branch = "main"` (0.12-compatible rewrite)
- **Hints**: `which-key.nvim` v3 on `VeryLazy`, `delay = 50`; `<leader>w` is a proxy for `<c-w>`, not a real mapping
- `<leader>c` is LSP code actions. LSP goto keys stay unprefixed (`gd`, `gr`, `K`) since they get typed constantly.
- Deliberately absent: inline completion (supermaven, copilot-style ghost text), noice, telescope, trouble, todo-comments, render-markdown, mason-lspconfig, mason-nvim-dap. Do not reintroduce them without a concrete need: ui2 covers noice's job, snacks covers the pickers, agentic is chat-only, diagnostics live in `snacks.picker.diagnostics`.

### LSP Configuration
- Uses the native `vim.lsp.config` / `vim.lsp.enable` / `LspAttach` API (Neovim 0.11+). Do **not** reintroduce `williamboman/*` repos or `handlers = {}`.
- `capabilities` must be a **table**, not a function: blink reads `vim.lsp.config["*"].capabilities` directly.
- Attach keymaps in the `LspAttach` autocmd; format on save in a buffer-scoped `BufWritePre` augroup.
- `nvim-lspconfig` is loaded but never `setup()`; it only puts server definitions (`cmd`, `filetypes`) on the runtimepath so `vim.lsp.enable("lua_ls")` works.
- Do not enable `rust_analyzer` or `csharp_ls` manually; rustaceanvim and easy-dotnet each start their own client.

### Treesitter
- `nvim-treesitter` is on `main`, which is a full rewrite: it installs parsers and ships queries, but does **not** enable highlighting. `ts.lua` starts it with a `FileType` autocmd that calls `vim.treesitter.start()` under `pcall`.
- Parsers install to `stdpath("data")/site` (the `main` default `install_dir`), not into the plugin directory.
- Installing parsers requires the `tree-sitter` CLI >= 0.26.1 and a C compiler. See Environment Notes.
- Add a language by adding it to the `parsers` list in `ts.lua`, then run `:TSUpdate`.
- The old `master`-branch markdown injections shim is gone; do not bring it back.

## Common Patterns

### Adding a New Plugin
1. Create `lua/plugins/plugin-name.lua`
2. Return the spec (prefer `opts = {}`)
3. Put keybindings in the spec's `keys` table
4. Verify: `nvim --headless -c 'Lazy! sync' -c 'qa'`, then `require` it

### Debugging Configuration
- `:lua vim.print(value)` to inspect
- `:checkhealth <plugin>` for a focused report
- `:Lazy profile` for startup cost
- Reload with `:lua dofile('init.lua')`

## Environment Notes

- `init.lua` prepends `~/.local/bin` to `$PATH`; the fish shell does not include it. `tree-sitter` and `dotnet-easydotnet` live there.
- `nvim-treesitter` (`main`) shells out to the `tree-sitter` CLI. It is the prebuilt Linux x64 release binary (`v0.27.2`) unpacked into `~/.local/bin`; without it parser installs fail while the config itself still loads.
- C# setup uses `dotnet-easydotnet` (a `dotnet tool`) plus easy-dotnet.nvim, with `alacritty` as the external terminal. Roslyn is installed by easy-dotnet as a dotnet tool, not by mason.
- Rust setup uses `rustaceanvim` for `rust-analyzer`, which comes from rustup, not mason. The `rust-analyzer` on `$PATH` is only a rustup proxy, so it must be installed per toolchain with `rustup component add rust-analyzer`; without it every launch fails with `Unknown binary 'rust-analyzer'` while the rest of the config looks fine. This bites hardest on a project that pins a toolchain in `rust-toolchain.toml` (the proxy resolves that toolchain, not `stable`), so list `rust-analyzer` in its `components` and install it for that toolchain.
- Agentic's `opencode-acp` provider shells out to `opencode acp`; the CLI is `/usr/bin/opencode` (v2.4.3), not managed by mason. If `opencode` is missing, the plugin loads fine but session creation fails.
- Mason exists only to install `lua_ls`, `codelldb`, and `netcoredbg`. Add to `ensure_installed` in `mason.lua` rather than adding an installer plugin.
- No `sudo` access; system-wide installs are not possible.
- Optional and present: `wl-clipboard` (`wl-paste`, used by agentic image paste), `xdg-utils` (`xdg-open`), `lazygit`. Optional and not installed: `dotnet-ef` (EF migrations), kitty/wezterm/ghostty (snacks image rendering).

## Notes for Agents
- Personal Neovim config; modify with care
- Plugin versions pinned in `lazy-lock.json` (gitignored, still authoritative locally)
- LSP formatting runs on save automatically
- Keep the config minimal and functional; prefer removing a spec over layering workarounds
