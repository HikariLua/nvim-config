# Neovim Configuration

Personal Neovim configuration for **Neovim 0.12 or newer**. Plugins are managed by [lazy.nvim](https://github.com/folke/lazy.nvim).

The configuration is split into two parts:

- `lua/plugins/` declares which plugins are installed.
- `lua/settings/` configures those plugins and Neovim features.

## Requirements

### Required

- Neovim **0.12.0 or newer**.
- Git, curl and tar.
- A C compiler and `make` for native plugin and parser builds.
- `tree-sitter-cli` **0.26.1 or newer**.
- LuaRocks support for Neorg's parser dependencies. Lazy.nvim manages rockspec dependencies through its built-in package support.

On Arch Linux, install the system tools with:

```bash
sudo pacman -S --needed git curl tar base-devel tree-sitter-cli luarocks
```

A Nerd Font is recommended for icons, but Neovim can run without one.

### Optional tools

Install these only for the languages and features you use:

- **Formatters:** `stylua`, `rustfmt`, `ktlint`, `gdformat`, `csharpier` and `eslint_d`.
- **Rust linting:** Clippy. With `rustup`, install it using `rustup component add clippy`; install `rustfmt` with `rustup component add rustfmt` if needed.
- **Language servers:** Java's `jdtls` and Kotlin's `kotlin_language_server` must be available separately. GDScript connects to the language server provided by the Godot editor.
- **Debug adapters:** `codelldb` for C, C++ and Rust, and `js-debug-adapter` for JavaScript and TypeScript. Mason installs Delve and Python's `debugpy`.

## Installation

1. Back up or move your current configuration:

   ```bash
   mv ~/.config/nvim ~/.config/nvim.backup
   ```

2. Copy the contents of this directory into `~/.config/nvim`. Make sure `init.lua` is directly inside that directory.

3. Start Neovim:

   ```bash
   nvim
   ```

4. Install and update plugins:

   ```vim
   :Lazy sync
   ```

5. Update Tree-sitter parsers if needed:

   ```vim
   :TSUpdate
   ```

Lazy.nvim is bootstrapped automatically by `init.lua` if it is not already installed. On an existing installation, use the current stable version of Lazy.nvim so its built-in rockspec support is available.

## How the configuration works

1. `init.lua` sets the leader keys, registers the `gotmpl` filetype, and bootstraps Lazy.nvim.
2. `lua/plugins/init.lua` loads the plugin specifications from `lua/plugins/core/` and `lua/plugins/extra/`.
3. Each plugin specification loads its settings module when the plugin starts, or the shared settings loader loads common settings.
4. `lua/settings/lsp/init.lua` loads each language-server configuration and enables it through Neovim's native LSP API. Mason installs the servers listed in its `ensure_installed` setting, but does not enable them automatically. This keeps one explicit LSP startup path.
5. `lua/theme.lua` applies the selected colorscheme and a few visual settings.

The leader and local leader keys are both **Space**.

## Folder and file layout

```text
.
├── init.lua                  # Startup and lazy.nvim setup
├── lazy-lock.json            # Locked plugin versions
├── lua/
│   ├── keymapping.lua        # General keymaps
│   ├── theme.lua             # Line numbers, yank highlight and colorscheme
│   ├── plugins/
│   │   ├── init.lua          # Loads all plugin specifications
│   │   ├── core/             # Main editing and development plugins
│   │   └── extra/            # Additional tools, UI and themes
│   └── settings/
│       ├── init.lua          # Loads shared settings
│       ├── lsp/
│       │   ├── init.lua      # Loads and enables language servers
│       │   ├── handlers.lua  # LSP keymaps
│       │   └── servers/      # One configuration file per language/server
│       ├── treesitter/
│       │   ├── init.lua      # Parser installation and highlighting
│       │   ├── textobjects.lua
│       │   └── incremental_selection.lua
│       └── snippets/         # Custom snippets
└── README.md
```

Most files directly inside `lua/settings/` configure one plugin or one general feature. `lua/plugins/` contains plugin declarations; `lua/settings/` contains their options and behavior.

## Plugins

### Core plugins

| Plugin | Purpose |
|---|---|
| `nvim-lspconfig` | Provides language-server definitions used with Neovim's native LSP API. |
| `mason.nvim` | Downloads and manages external development tools. |
| `mason-lspconfig.nvim` | Connects Mason to the LSP setup and installs the configured servers. Automatic server enabling is disabled to avoid duplicate clients. |
| `nvim-cmp` | Shows code-completion suggestions. |
| `cmp-nvim-lsp` | Adds language-server completion results to `nvim-cmp` and advertises completion capabilities. |
| `cmp-buffer` | Suggests words from the current buffer. |
| `cmp_luasnip` | Adds LuaSnip snippets to completion. |
| `cmp-path` | Provides filesystem path suggestions. Installed, but not currently enabled as a completion source. |
| `cmp-cmdline` | Provides command-line completion. Installed, but command-line completion is not currently configured. |
| `LuaSnip` | Expands and manages code snippets. |
| `friendly-snippets` | Provides a collection of ready-made snippets. |
| `nvim-autopairs` | Automatically inserts matching brackets, parentheses and quotes. It is integrated with completion. |
| `auto-save.nvim` | Saves the current buffer when leaving Insert mode. |
| `Comment.nvim` | Adds shortcuts for commenting and uncommenting code. |
| `conform.nvim` | Runs formatters manually and on save, with LSP formatting as a fallback. |
| `oil.nvim` | File manager. It replaces netrw, so `nvim .` opens Oil. |
| `vim-sleuth` | Detects indentation settings from the current file. |
| `telescope.nvim` | Fuzzy finder for files, buffers, text, diagnostics, help and LSP results. |
| `telescope-fzf-native.nvim` | Speeds up Telescope's fuzzy matching. |
| `nvim-treesitter` | Installs parsers and provides syntax highlighting and indentation. |
| `nvim-treesitter-textobjects` | Selects, moves between and swaps syntax objects such as functions, classes and parameters. |

### Additional plugins

| Plugin | Purpose |
|---|---|
| `nvim-dap` | Debug Adapter Protocol client. |
| `nvim-dap-ui` | Displays debugging controls, scopes, variables and sessions. |
| `nvim-dap-virtual-text` | Shows variable values beside code while debugging. |
| `nvim-dap-go` | Adds Go debugging support. |
| `mason-nvim-dap.nvim` | Installs and connects supported debug adapters through Mason. |
| `vim-fugitive` | Git commands and workflow inside Neovim. |
| `vim-rhubarb` | Adds GitHub support to Fugitive. |
| `gitsigns.nvim` | Shows Git changes in the sign column and provides hunk actions. |
| `indent-blankline.nvim` | Displays indentation guides. |
| `lualine.nvim` | Provides the statusline at the bottom of the window. |
| `neorg` | Organizes and edits notes in the Norg format. |
| `nvim-surround` | Adds, changes and removes surrounding brackets, quotes and other pairs. |
| `vim-godot` | Adds Godot-specific editor support. |
| `which-key.nvim` | Shows available keybindings after a leader-key prefix. |

### Themes

Catppuccin is the active theme (`catppuccin-mocha`). The other installed themes are available to select in `lua/theme.lua` or through `:colorscheme`:

- OneDark
- Nightfox
- TokyoNight
- Rose Pine
- Moonfly
- Dracula
- Godot Color
- Newpaper
- PaperColor
- Sonokai

### Plugin dependencies

These plugins are installed to support other plugins:

- `plenary.nvim`: shared Lua utilities, used by Telescope and other plugins.
- `nvim-web-devicons`: file and folder icons for Oil and Telescope.
- `fidget.nvim`: LSP progress notifications.
- `lazydev.nvim`: Lua development support for Neovim configuration files.
- `nvim-nio`, `nui.nvim`, `pathlib.nvim` and `lua-utils.nvim`: helper libraries used by other plugins.

## Language servers

Mason automatically installs the following servers:

| Language | Server |
|---|---|
| Bash | `bashls` |
| C and C++ | `clangd` |
| C# | `csharp_ls` |
| CSS | `cssls`, `cssmodules_ls` |
| Go | `gopls` |
| HTML | `html` |
| JSON and JSONC | `jsonls` |
| Lua | `lua_ls` |
| Python | `pyright` |
| Rust | `rust_analyzer` |
| SQL | `sqlls` |
| Svelte | `svelte` |

These servers are configured too, but are not in Mason's automatic install list: `gdscript`, `jdtls` (Java) and `kotlin_language_server` (Kotlin). Make sure their required programs or editor services are available.

Each server has its own file in `lua/settings/lsp/servers/`. Shared LSP keymaps are in `lua/settings/lsp/handlers.lua`.

## Formatting and Rust linting

Formatters are configured in `lua/settings/conform.lua`:

| Filetype | Formatter |
|---|---|
| Lua | `stylua` |
| Rust | `rustfmt` |
| Kotlin | `ktlint` |
| GDScript | `gdformat` |
| C# | `csharpier` |
| JavaScript, JSX, TypeScript, TSX and Vue | `eslint_d` |

For filetypes without a configured formatter, Conform falls back to an attached LSP formatter when one is available.

- `:Format` or `<leader>l`: format the current buffer or selection.
- `:FormatToggle`: enable or disable format-on-save.
- Formatting runs automatically on save while enabled.

Rust linting is separate from formatting. `rust_analyzer` runs **Clippy** on save and checks all targets. `rustfmt` formats the code. Verify both tools with:

```bash
cargo clippy --version
rustfmt --version
```

## Debugging

- **Go:** Delve, installed by Mason; configured through `nvim-dap-go`.
- **Python:** `debugpy`, installed by Mason.
- **C, C++ and Rust:** `codelldb` must be installed separately and available on `PATH`.
- **JavaScript and TypeScript:** `js-debug-adapter` must be installed separately and available on `PATH`.

Debugging settings and keymaps are in `lua/settings/dap.lua`.

## Notes

- Neorg's default workspace is `~/hikari.d/notes/hikari-norg`. Change it in `lua/settings/neorg.lua` if needed.
- JSONC files use the JSON5 Tree-sitter parser. Verilog files use the SystemVerilog parser.
- Python and GDScript use Tree-sitter highlighting, but Tree-sitter indentation is disabled for those filetypes.
- `lazy-lock.json` records the plugin versions used by this configuration.
