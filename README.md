# nvim_config

My personal Neovim setup, built on [lazy.nvim](https://github.com/folke/lazy.nvim).
It's tuned for Java, C++, Python (including Jupyter-style notebooks), Rust, Fortran,
web dev and Arduino, with LSP, debugging and a code runner wired up for each.

> Built and used on Arch Linux. It should work on other Linux distros and macOS,
> but a few paths (JDK locations, `clang++-19`) may need adjusting.

---

## Features

- **LSP** through Mason (`mason.nvim`, `mason-lspconfig`, `mason-tool-installer`): pyright, jdtls, clangd, lua_ls, fortls, html/css/tailwind/svelte, and more
- **Java** via `nvim-jdtls`: IntelliJ-style refactors, organize imports, test class/method
- **Debugging** via `nvim-dap` + `nvim-dap-ui`: C/C++ (codelldb, auto-compiles before launch) and Java
- **Notebooks**: `pyworks.nvim` + `molten-nvim` + `jupytext.nvim` + `image.nvim` (run `# %%` cells, inline plots in kitty)
- **Code runner**: one-key run for Python, Java, Rust and TypeScript (`code_runner.nvim`)
- **Formatting & linting**: `conform.nvim` (black, isort, stylua, prettier, google-java-format, …) and `nvim-lint`
- **Completion & snippets**: `nvim-cmp`, LuaSnip, friendly-snippets
- **Navigation**: Telescope (+ fzf-native), neo-tree, bufferline, vim-tmux-navigator
- **Quality of life**: which-key, gitsigns, lazygit, trouble, todo-comments, nvim-ufo folds, auto-session, surround, autopairs
- **AI**: `claude-code.nvim`
- **Theme**: Catppuccin Mocha
- **VS Code**: when loaded by the VS Code Neovim extension, only a minimal plugin set (`lua/vsplugins`) is used

---

## Requirements

**Core**

- Neovim **0.11+** (uses `vim.lsp.enable`)
- `git`, `make`, a C compiler (for `telescope-fzf-native` and treesitter parsers)
- `ripgrep` and `fd` (Telescope search)
- A [Nerd Font](https://www.nerdfonts.com/) in your terminal
- Node.js + npm (several Mason tools need it)

**Per language (install only what you use)**

| Language          | Needs                                                                                                    |
| ----------------- | -------------------------------------------------------------------------------------------------------- |
| Python            | `python3`, [`uv`](https://github.com/astral-sh/uv) (pyworks uses it to build `.venv`)                    |
| Notebooks / plots | [kitty](https://sw.kovidgoyal.net/kitty/) terminal for inline images (falls back to no images elsewhere) |
| Java              | JDK 21 and/or 25 at `/usr/lib/jvm/java-{21,25}-openjdk/` (edit `after/plugin/jdtls.lua` if yours differ) |
| C / C++           | `clang++-19`, `codelldb` on `$PATH`                                                                      |
| Rust              | `rustc`                                                                                                  |
| TypeScript        | `deno` (code runner)                                                                                     |
| Git UI            | `lazygit`                                                                                                |

Most language servers, formatters and debug adapters install themselves through Mason on first launch.

---

## Installation

```bash
# 1. Back up any existing config
mv ~/.config/nvim ~/.config/nvim.bak 2>/dev/null
mv ~/.local/share/nvim ~/.local/share/nvim.bak 2>/dev/null

# 2. Clone
git clone https://github.com/SnowyDevo/nvim_config.git ~/.config/nvim

# 3. Launch — lazy.nvim bootstraps itself and installs everything
nvim
```

After the first launch:

1. Wait for lazy.nvim and Mason to finish (`:Lazy`, `:Mason` to watch progress).
2. Run `:UpdateRemotePlugins` once (needed by molten), then restart Neovim.
3. Run `:checkhealth` to see what's still missing.

Plugin versions are pinned in `lazy-lock.json`. Use `:Lazy restore` to match them exactly, or `:Lazy update` to move to the latest.

---

## Layout

```
init.lua                      entry point
lua/
├── config/lazy.lua           lazy.nvim bootstrap + plugin imports
├── core/
│   ├── options.lua           editor options
│   └── keymaps.lua           global keymaps (incl. DAP F-keys)
├── plugins/                  one file per plugin spec
│   ├── lsp/                  mason, jdtls, arduino, ufo, …
│   ├── theme/                catppuccin
│   ├── utils/
│   │   ├── testing_environments/   nvim-dap, code-runner, pyworks/molten
│   │   ├── file_explore/
│   │   └── ai/               claude-code
│   └── disabled/             specs kept for reference, not loaded
└── vsplugins/                minimal set used inside VS Code
after/plugin/jdtls.lua        Java LSP start-up + jdtls keymaps
```

To add a plugin, drop a new file returning a lazy.nvim spec into any imported folder under `lua/plugins/`.

---

## Key bindings

Leader is **Space**. Press `<leader>` and wait for which-key to see everything.

**Debugging**

| Key        | Action            |
| ---------- | ----------------- |
| `F5`       | Start / continue  |
| `F9`       | Toggle breakpoint |
| `F8`       | Step over         |
| `F7`       | Step into         |
| `Shift+F8` | Step out          |

**Running code**

| Key           | Action                |
| ------------- | --------------------- |
| `<leader>rr`  | Run code              |
| `<leader>rf`  | Run current file      |
| `<leader>rft` | Run file in a new tab |
| `<leader>rp`  | Run project           |
| `<leader>rc`  | Close runner          |

**Java (jdtls)**

| Key                           | Action                               |
| ----------------------------- | ------------------------------------ |
| `<leader>ji`                  | Organize imports                     |
| `<leader>jxv` / `jxc` / `jxm` | Extract variable / constant / method |
| `<leader>jtc` / `jtm`         | Test class / nearest method          |

**Notebooks (pyworks)**

| Key          | Action                          |
| ------------ | ------------------------------- |
| `<leader>pi` | Install missing Python packages |

**General**

| Key                | Action                        |
| ------------------ | ----------------------------- |
| `<leader>k`        | Signature help                |
| `<leader>cl`       | Toggle Claude Code            |
| `<leader>cc`       | Open this config in a new tab |
| `` `wq ``          | Save all and quit             |
| `` `qq ``          | Quit all without saving       |
| `J` / `K` (visual) | Move selection down / up      |
| `zR` / `zM`        | Open / close all folds        |

---

## Notes

- Notebook plugins (pyworks, molten, jupytext) only load when the current folder looks like a Python project (`pyproject.toml`, `requirements.txt`, `.venv`, or any `.py` file).
- C++ debugging compiles `*.cpp` in the current folder to `main` with `-g -O0` before launching.
- Images in notebooks are disabled over SSH and outside kitty.

## License

Personal config; feel free to copy anything useful.
