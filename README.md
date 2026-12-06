# Neovim Config

A personal, batteries-included Neovim setup in pure Lua. Built around three
daily drivers — **Java / Spring Boot**, the web stack (**TypeScript,
Angular, HTML/CSS**) and **SQL databases** — plus an **Obsidian-style
Markdown** workflow and **C# / Unity** support.

Managed by [lazy.nvim](https://github.com/folke/lazy.nvim), themed with
**Catppuccin Mocha**, tested with headless specs.

---

## Table of Contents

- [Highlights](#highlights)
- [Requirements](#requirements)
- [Installation](#installation)
- [Usage](#usage)
- [Architecture](#architecture)
- [Testing](#testing)
- [Customization](#customization)
- [Notes & Caveats](#notes--caveats)

---

## Highlights

- **Java (Spring Boot)** — `nvim-jdtls` with Lombok agent, `java-debug-adapter`
  and `java-test` bundles wired straight into jdtls, JUnit run/test keymaps.
- **SQL databases** — automatic PostgreSQL / MySQL / SQLite detection from
  env, `.env`, Spring, Rails, Prisma, Django and compose files. Picks
  `postgres_lsp` or `sqls`, provides live or static type completion, dialect
  syntax and `sqlfluff` + column-alignment formatting.
- **C# / Unity** — Roslyn LSP, `unitykit.nvim` completion, and a diagnostic
  filter that hides Roslyn's `IDE0051` only for Unity message methods.
- **New-file templates** — `BufNewFile` skeletons for Java (`package` from
  `src/main|test/java` + `public class <Name>`, plus `main` for standalone
  files), C, C++, headers, C#, Go, Kotlin, Rust and PHP; existing files are
  never touched.
- **Markdown / Obsidian** — a hand-written editing core: emphasis toggles,
  links, wikilinks, headings, checkboxes, quotes, and list continuation with
  automatic ordered-list renumbering. Rendered in-buffer by `render-markdown.nvim`.
- **Web frontend indentation** — a custom `indentexpr` (VSCode `onEnterRules`
  logic) replaces Treesitter indent for HTML/Angular/JS/TS/JSX so `<div>`,
  `{`, `(` and `[` break exactly the way you expect.
- **Completion & linting** — `nvim-cmp` with LSP, buffer, path, LuaSnip,
  `db_types` and `unitykit` sources; autopairs, autotag, and `htmlhint`
  linting for HTML/Angular.
- **LSP everywhere** — installs and configures 20+ servers via Mason:
  jdtls, vtsls, pyright, gopls, rust-analyzer, clangd, angular, kotlin,
  html/css/json/eslint/tailwind/yaml/bash/dockerfile, lua-language-server,
  roslyn, postgres/sqls, marksman and more.
- **Inline AI** — `opencode.nvim` in a right-side pane, context-aware
  (current file, selection, diagnostics).
- **UI polish** — Catppuccin Mocha, Lualine, Bufferline (pinned buffers),
  Neo-tree, Telescope, Noice, indent-blankline.
- **Formatting on save** — `conform.nvim` formats most filetypes on write,
  with indent settings synchronized to the formatter config. Markdown is
  intentionally excluded.
- **Headless test suite** — 30 plain `nvim --headless` specs, no framework
  needed.

---

## Requirements

| Requirement | Notes |
| :-- | :-- |
| **Neovim ≥ 0.11** | Uses `vim.lsp.config`, `vim.treesitter.start`, and the `main` branch of nvim-treesitter. |
| **git**, **ripgrep** | Plugin bootstrap and Telescope live-grep. |
| **JDK 21** | jdtls runtime is hardcoded to `/usr/lib/jvm/java-21-openjdk` (see [Notes](#notes--caveats)). |
| **Maven or Gradle** | For Java project roots (`pom.xml`, `mvnw`, `gradlew`, `.git`). |
| **Node.js + npm** | Mason's npm-based packages: Prettier, ESLint, vtsls, Pyright, Tailwind and Angular language servers. |
| **Python 3 + pip** | Mason installs `sqlfluff` for SQL formatting. Optional if you do not edit SQL. |
| **`psql`** *(optional)* | Enables live PostgreSQL type lookup. Without it the static PostgreSQL type list is used. |
| **C compiler + `tree-sitter` CLI** | Building Treesitter parsers. |
| **Nerd Font** | `JetBrainsMono Nerd Font` is the GUI font. |
| **Clipboard provider** | `xclip` or `wl-clipboard` for the `clipboard=unnamedplus` setup. |
| **.NET SDK / Unity** *(optional)* | C#, Roslyn LSP and `unitykit.nvim` support. |
| **Android SDK** *(optional)* | Kotlin LSP expects `/opt/android-sdk` in `lua/plugins/mason.lua`. |
| **Alacritty** *(optional)* | Used by the Neovide `<C-S-n>` keymap. |
| **`latex2text`** *(optional)* | LaTeX conversion in `render-markdown.nvim`. |

Optional language toolchains (Go, Rust, C/C++, Python, etc.) are only needed
when you actually work in those languages.

---

## Installation

> Back up anything already in `~/.config/nvim` first.

```bash
git clone git@github.com:AliFuatAkyemis/Neovim-Config.git ~/.config/nvim
nvim
```

On first launch `lazy.nvim` bootstraps itself, then installs every plugin:

1. Wait for Lazy to finish — `:Lazy` to inspect.
2. `:Mason` — verify `jdtls`, `java-debug-adapter`, `java-test` and the other
   servers are installed.
3. `:TSUpdate` — builds the Treesitter parsers listed in
   `lua/plugins/treesitter.lua`.
4. Optional: `:checkhealth` for provider and clipboard diagnostics.

`lazy-lock.json` is **gitignored** on purpose, so plugins track their latest
compatible revisions after a fresh clone.

---

## Usage

Leader is <kbd>Space</kbd>; local leader is <kbd>\\</kbd>.

### Global

| Key | Action |
| :-- | :-- |
| `<C-p>` | Find files (Telescope) |
| `<leader>fg` | Live grep |
| `<C-n>` | Toggle Neo-tree |
| `<leader>j` | Neo-tree window: expand/collapse focused node |
| `<C-j>` | Terminal: opens below the text window (or the current window when no text window is open) in the startup directory; if it is open but unfocused, focuses it; if it is focused, closes it and returns to the window it was entered from (Neo-tree, opencode, or text). `<Esc>` leaves Terminal mode for normal-mode scrolling (`hjkl`, `gg/G`, `Ctrl-u/d`, visual selection); `i/I/a/A` return to Terminal mode. In normal mode `<Esc>` is forwarded to the running program (`vim`, `less`, `fzf`) |
| `<leader>w` | Save file |
| `<leader>f` | Format buffer (conform) |
| `<leader>?` | Buffer-local keymaps (which-key) |
| `<C-k>` | Floating diagnostic |
| `<M-CR>` | Add the missing import for the underlined symbol (normal / insert, no menu; picks the module already imported in the file, else the first candidate) |
| `<C-M-CR>` | All LSP code actions in a Telescope picker (normal / insert; insert leaves insert mode so the prompt is usable) |
| `<leader>r` | Clear search highlight + redraw |
| `<leader>up` | Toggle LSP progress |
| `<leader>un` | Dismiss all Noice notifications |

Conform also runs automatically on save for every configured filetype except
`markdown` and `opencode_output`. Java/Kotlin use a 3 s timeout; SQL uses 5 s.
`htmlhint`
runs for `html`/`htmlangular` on buffer enter, write, and insert-leave, with
Angular-specific false positives filtered out.

### LSP

These mappings are created when an LSP client attaches:

| Key | Action |
| :-- | :-- |
| `K` | Hover documentation |
| `gd` | Go to definition |
| `gD` | Go to declaration |
| `gi` | Go to implementation |
| `gr` | References |
| `<leader>rn` | Rename symbol |
| `<leader>ca` | Code action (normal / visual) |
| `<M-CR>` | Add missing import with smart candidate pick |
| `<C-M-CR>` | Full code-action picker |

`<leader>?` shows the current buffer's local mappings, including any
LSP-attached ones.

### Telescope prompt

Telescope prompt input uses readline-style editing: `<C-u>` delete to start,
`<C-w>` delete word, `<C-k>` delete to end, `<C-e>` end of line, `<C-b>` /
`<C-f>` one char left / right, `<C-d>` delete forward. `<Esc>` closes the
picker on the first press.

### Buffers & Windows

| Key | Action |
| :-- | :-- |
| `L` / `H` | Next / previous buffer |
| `<leader>x` | Close buffer, keep the split layout |
| `<leader>bp` | Pin / unpin buffer (Bufferline) |

### Motion & Editing

| Key | Action |
| :-- | :-- |
| `<C-l>`, `<C-Right>` | Next word — normal/insert stop at the word end before wrapping; visual uses native `<C-Right>` |
| `<C-h>`, `<C-Left>` | Previous word — normal, insert and all visual modes (visual, visual-line, visual-block) |
| `<C-a>` | Start of line in insert mode (also Neo-tree create/rename/move inputs) |
| `<C-BS>` | Delete previous word (insert) |
| `<C-H>`, `<C-BS>` | Delete previous word (cmdline) |
| `<C-Del>` | Delete next word (insert; cmdline also mapped) |
| `Tab` / `S-Tab` (insert) | Completion / snippet navigation |

`<C-h>` / `<C-l>` mirror <kbd>Ctrl</kbd>+<kbd>←</kbd> / <kbd>Ctrl</kbd>+<kbd>→</kbd>. Insert-mode
`<C-h>` no longer deletes; word deletion there is `<C-BS>` (requires a terminal
with Kitty Keyboard Protocol support — Alacritty 0.13+).

### Clipboard

`clipboard=unnamedplus` is enabled, so `y`/`p` use the system clipboard through
the unnamed register. The explicit clipboard mappings below are also available:

| Key | Action |
| :-- | :-- |
| `y` / `p` | Use the system clipboard through `unnamedplus` |
| `<leader>y` | Yank line/selection to the system clipboard explicitly |
| `<leader>p` / `<leader>P` | Paste from clipboard (after / before) |
| `<C-S-c>` | Copy selection to clipboard (visual) |
| `<C-S-v>` | Paste from clipboard (normal / visual / insert / cmd) |

### Comments

One key everywhere: `gc`. It uses the buffer's `commentstring`, so Java/TS get
`//`, Lua gets `--`, and filetypes with block comments get `/* ... */` where
supported.

| Mode | Action |
| :-- | :-- |
| Normal | Toggle the line-comment token on the current line |
| Visual line, 1 line | Toggle the line-comment token |
| Visual line, 2+ lines | Formatter-style `/*` + ` * ` block when the filetype supports block comments (Java included); otherwise line comments |
| Visual block | Wrap only the selected part of each line in `/* ... */` |

Blocks are uncommented even after the formatter rewrites them (`*` prefixes,
spacing or tab variations). `gcc`, `gb`, `gco` and the other Comment.nvim
mappings are removed; `gc` is the only comment key.

### Markdown & Obsidian

Active in `markdown` buffers only.

| Key | Action |
| :-- | :-- |
| `<C-b>` | **Bold** (normal / visual / insert) |
| `<C-i>`, `Tab` | *Italic* (normal / visual / normal-mode Tab; insert Tab is completion) |
| `<C-e>` | `Inline code` (normal / visual / insert) |
| `<C-s>` | ~~Strikethrough~~ (normal / visual / insert) |
| `<leader>lh` | ==Highlight== (normal / visual) |
| `<C-k>` | Insert link `[text](url)` (normal / visual / insert) |
| `<leader>l` | Insert wikilink `[[Note]]` (normal / visual) |
| `<C-1>` … `<C-6>` | Heading level 1–6 (normal / insert; press again to clear) |
| `<C-Enter>` | Toggle checkbox `- [ ] ↔ - [x]` (normal / insert) |
| `<Enter>` | Continue list / next ordered number |
| `<Shift-Enter>` | Soft break, aligned to the item's content column |
| `o` | New item below |
| `<leader>q` | Toggle block quote (normal / visual) |
| `Tab` / `S-Tab` (visual) | Indent / outdent |
| `Tab` / `S-Tab` (insert) | Completion / snippet navigation |

Behavioral details:

- Emphasis toggles the **whole span** the cursor sits in, and handles
  `***bold italic***` style combinations without corrupting them.
- Ordering is renumbered on edits and on insert-leave, skipping fenced code
  blocks.
- Normal-mode `<Enter>` only toggles *existing* checkboxes; it never converts a
  plain list item into one.
- Obsidian workspaces are configured in `lua/plugins/obsidian.lua`; opening
  Neovim in a directory containing `.obsidian/` registers that vault
  automatically without duplicating a known path.

### Java (jdtls)

Buffer-local, loaded from `ftplugin/java.lua`.

| Key | Action |
| :-- | :-- |
| `<leader>jo` | Organize imports |
| `<leader>jc` | Extract constant |
| `<leader>jv` | Extract variable |
| `<leader>jt` | Run test class |
| `<leader>jT` | Run nearest test method |
| `K` | Hover documentation |
| `gd` | Go to definition |

The generic LSP mappings (`gD`, `gi`, `gr`, `<leader>rn`, `<leader>ca`) are
also available in Java buffers.

### SQL / databases

SQL buffers use automatic project detection from the nearest root marker:
`.git`, `package.json`, `pom.xml`, Gradle files, `Gemfile`, `manage.py`,
`composer.json`, `go.mod`, `mix.exs`, `Cargo.toml` or
`postgres-language-server.jsonc`.

Detection order: environment variables → `.env*` → Spring Boot → Rails →
Prisma → Django → Docker/Podman compose. Supported databases:

| Database | LSP | Type completion | Syntax override |
| :-- | :-- | :-- | :-- |
| PostgreSQL | `postgres_lsp` | Live `pg_type` catalog when `psql` exists; static fallback otherwise | `postgres` |
| MySQL / MariaDB | `sqls` | Static list | `mysql` |
| SQLite | `sqls` | Static list | default `sql` |

The `db_types` completion source only suggests types inside DDL (`CREATE TABLE`
or `ALTER TABLE ... ADD COLUMN`). With no detected connection, no SQL LSP
attaches; snippets and the static PostgreSQL type list remain available, and a
single informational notification is shown.

| Command | Action |
| :-- | :-- |
| `:DbDetectInfo` | Show detected kind, source, root, masked DSN, attached LSP and type source |
| `:DbDetectRefresh` | Clear the detection cache, restart SQL clients and retry open SQL buffers |
| `:DbTypesRefresh` | Clear the type-completion cache |

SQL is formatted on save with `sqlfluff`, then `sql_align` aligns single-line
columns in `CREATE TABLE` definitions. Passwords are masked in notifications and
never written to disk by the detection code.

### C# / Unity

C# buffers use Roslyn LSP. In Unity projects (`Assets/` plus
`ProjectSettings/ProjectVersion.txt`), `unitykit.nvim` provides Unity-aware
completion, and `config/unity_diagnostics.lua` hides Roslyn's `IDE0051`
(“unused private member”) only for Unity message methods such as `Awake`,
`Start`, `Update` or `OnCollisionEnter`. Other unused private members keep
their warning, and `IDE0052` is untouched.

The C# file template derives a file-scoped namespace from the nearest `.csproj`
and uses `Main(string[] args)` as the entry point.

### AI (opencode.nvim)

| Key | Action |
| :-- | :-- |
| `<leader>o…` | opencode actions (prefix `<leader>o`) |
| `<leader>out` | Toggle tool output |
| `<leader>our` | Toggle reasoning output |
| `<leader>oum` | Toggle max messages |

### Neovide

| Key | Action |
| :-- | :-- |
| `<F11>` | Toggle fullscreen |
| `<C-S-n>` | Open Alacritty in the current directory |

These mappings only exist when Neovim is running under Neovide.

---

## Architecture

```text
~/.config/nvim/
├── init.lua                  # Entry: leader → core config → plugins → keymaps
├── ftplugin/
│   ├── java.lua              # jdtls + Lombok + debug/test bundles
│   └── markdown.lua          # Markdown keymaps (buffer-local, thin wiring)
├── lib/
│   └── lombok.jar            # Fallback Lombok agent
├── queries/
│   └── typescript/injections.scm   # Treesitter injection override
├── lua/
│   ├── config/               # Non-plugin core
│   │   ├── options.lua       # vim.opt, autocmds, htmlangular detection
│   │   ├── lazy.lua          # lazy.nvim bootstrap + { import = "plugins" }
│   │   ├── keymaps.lua       # Global keymaps + layout manager
│   │   ├── terminal.lua      # <C-j> terminal toggle + terminal-normal <Esc> mode
│   │   ├── indent.lua        # Custom indentexpr (VSCode onEnterRules)
│   │   ├── indent_sync.lua   # Formatter config → buffer indent sync
│   │   ├── comments.lua      # Single gc comment toggle (formatter-aware)
│   │   ├── templates.lua     # BufNewFile skeletons (9 languages)
│   │   ├── markdown.lua      # Obsidian-style markdown engine (pure logic)
│   │   ├── lsp_import.lua    # <M-CR> missing-import action + <C-M-CR> action list
│   │   ├── prompt_keys.lua   # Telescope prompt readline-style input keys
│   │   ├── empty_buffer.lua  # [No Name] cleanup and placeholder restore
│   │   ├── sql_assist.lua    # SQL snippets + db_types cmp source
│   │   ├── sql_align.lua     # CREATE TABLE column alignment
│   │   ├── unity_diagnostics.lua  # Unity-only IDE0051 filtering
│   │   └── db/
│   │       ├── detect.lua    # Root + adapter pipeline + commands
│   │       ├── project.lua   # Project root markers
│   │       ├── url.lua       # DSN normalization and masking
│   │       ├── yaml.lua      # Small YAML reader for Spring/compose
│   │       ├── fs.lua        # Safe file reading helpers
│   │       ├── types.lua     # Dialect type lists and pg_type query
│   │       ├── lsp.lua       # pgls env, sqls connection, syntax override
│   │       └── adapters/     # env, dotenv, spring, rails, prisma, django, compose
│   └── plugins/              # One file per plugin group (lazy specs)
└── tests/                    # Headless specs + fixtures/db
```

**Load order** — `init.lua` sets `mapleader` first, then loads
`config.options`, `config.db.detect.setup()` and
`config.unity_diagnostics.setup()`, then `config.lazy` (which bootstraps
lazy.nvim and imports every module in `lua/plugins/`), then `config.keymaps`,
`config.empty_buffer.setup()`, `config.templates` and
`config.comments.setup()`. `config.keymaps` also requires `config.terminal`,
which captures the startup working directory for the `<C-j>` terminal.

**File templates** — `config/templates.lua` seeds a buffer only when it is a
brand-new, empty file (`BufNewFile` + pristine-buffer check). Java derives the
`package` line when the path contains `src/main/java` or `src/test/java`, and
the class name is PascalCased from the filename. Files outside those project
layouts are treated as standalone and get a `main` method. Python is
intentionally left empty. Headers get `#ifndef` guards named after the file. C#
uses the filename as the class name with a `Main(string[] args)` entry point
and a file-scoped `namespace` derived from the nearest `.csproj` (project name +
subfolders); without a `.csproj` it emits no namespace. Go, Kotlin and Rust get
a bare `main`; PHP gets the `<?php` opener. Ruby is intentionally empty.
Neo-tree creates files without opening a buffer, so its `file_added` event feeds
zero-byte files through the same builder (`seed_file`).

**Filetype layer** — `ftplugin/` and the `FileType` autocmds in
`config/options.lua`, `lua/plugins/treesitter.lua`, `lua/plugins/mason.lua` and
`lua/plugins/lint.lua` attach LSP, indent, lint and keymaps only where they
belong, keeping global state untouched.

**Markdown split** — `lua/config/markdown.lua` holds the logic (cursor
geometry, span detection, list parsing and renumbering) and defines no
keymaps; `ftplugin/markdown.lua` only binds keys to it. This is what makes the
engine testable headlessly.

**Web indentation** — for `html`, `htmlangular`, `javascript`, `typescript`
and JSX/TSX, Treesitter indent is deliberately disabled and `indent.lua`'s rule
table (`mode` / `before` / `before_not` / `current` / `action`) drives
`indentexpr` instead.

**Layout manager** — an autocmd group in `config/keymaps.lua` pins Neo-tree to
the far left (~25%) and the opencode pane to the far right, re-applying widths
whenever windows open, close or the editor resizes. Terminal height follows a
ratio of the current editor height.

**SQL detection** — `lua/config/db/adapters/init.lua` runs adapters in a fixed
order (`env`, `dotenv`, `spring`, `rails`, `prisma`, `django`, `compose`).
Each adapter is isolated with `pcall`; the first valid connection wins and is
cached per project root. `:DbDetectRefresh` clears that cache and re-runs
detection for open SQL buffers.

**Empty buffer cleanup** — `config/empty_buffer.lua` removes leftover
`[No Name]` buffers/tabs after a real file opens and restores a normal
placeholder when the last file closes.

---

## Testing

The specs run against a **clean** Neovim (`-u NONE`) and load only the code
under test. From the repository root:

```bash
nvim --headless -u NONE -l tests/comments_spec.lua
nvim --headless -u NONE -l tests/db_adapters_compose_spec.lua
nvim --headless -u NONE -l tests/db_adapters_django_spec.lua
nvim --headless -u NONE -l tests/db_adapters_env_spec.lua
nvim --headless -u NONE -l tests/db_adapters_prisma_spec.lua
nvim --headless -u NONE -l tests/db_adapters_rails_spec.lua
nvim --headless -u NONE -l tests/db_adapters_spring_spec.lua
nvim --headless -u NONE -l tests/db_detect_spec.lua
nvim --headless -u NONE -l tests/db_lsp_attach_spec.lua
nvim --headless -u NONE -l tests/db_lsp_spec.lua
nvim --headless -u NONE -l tests/db_project_spec.lua
nvim --headless -u NONE -l tests/db_sql_assist_spec.lua
nvim --headless -u NONE -l tests/db_types_spec.lua
nvim --headless -u NONE -l tests/db_url_spec.lua
nvim --headless -u NONE -l tests/db_yaml_spec.lua
nvim --headless -u NONE -l tests/empty_buffer_spec.lua
nvim --headless -u NONE -l tests/indent_sync_spec.lua
nvim --headless -u NONE -l tests/keymap_word_nav_spec.lua
nvim --headless -u NONE -l tests/layout_column_spec.lua
nvim --headless -u NONE -l tests/lsp_import_spec.lua
nvim --headless -u NONE -l tests/markdown_list_spec.lua
nvim --headless -u NONE -l tests/markdown_mapping_spec.lua
nvim --headless -u NONE -l tests/neotree_mapping_spec.lua
nvim --headless -u NONE -l tests/obsidian_checkbox_spec.lua
nvim --headless -u NONE -l tests/obsidian_cwd_spec.lua
nvim --headless -u NONE -l tests/prompt_keys_spec.lua
nvim --headless -u NONE -l tests/sql_align_spec.lua
nvim --headless -u NONE -l tests/templates_spec.lua
nvim --headless -u NONE -l tests/terminal_normal_mode_spec.lua
nvim --headless -u NONE -l tests/terminal_toggle_spec.lua
```

Each prints `ok` / `FAIL` lines and exits non-zero on failure, so they drop
into CI as-is.

| Spec | Covers |
| :-- | :-- |
| `comments_spec` | `gc` normal/line/block toggles, formatter-style blocks, `//` round-trip |
| `db_adapters_env_spec` | Environment and `.env*` parsing, safe file reading |
| `db_adapters_spring_spec` | Spring `application.properties` / YAML datasource detection |
| `db_adapters_rails_spec` | Rails `database.yml`, `development` selection, adapter mapping |
| `db_adapters_prisma_spec` | Prisma provider and `env(...)` / literal URL handling |
| `db_adapters_django_spec` | Django `DATABASES` and `BASE_DIR` SQLite paths |
| `db_adapters_compose_spec` | Compose services, published ports and adapter order |
| `db_detect_spec` | Detection priority, cache, invalidate behaviour and commands |
| `db_lsp_spec` | pgls env, sqls connection and dialect override |
| `db_lsp_attach_spec` | PostgreSQL → `postgres_lsp`; MySQL/SQLite → `sqls` |
| `db_project_spec` | Project-root marker detection |
| `db_sql_assist_spec` | `db_types` completion source and SQL snippets |
| `db_types_spec` | Static dialect type lists and alias mapping |
| `db_url_spec` | DSN normalization, part composition and password masking |
| `db_yaml_spec` | Minimal YAML reader used by Spring/compose adapters |
| `empty_buffer_spec` | Leftover `[No Name]` buffer/tab removal and placeholder restore |
| `indent_sync_spec` | Formatter config → buffer indent resolution and formatter args |
| `keymap_word_nav_spec` | `<C-h>` / `<C-l>` aliases — normal, insert and all visual modes |
| `layout_column_spec` | Stacked windows share one column; separate columns resize the focused editor |
| `lsp_import_spec` | `<M-CR>` diagnostic targeting, import filter, smart candidate pick, `<C-M-CR>` mappings |
| `markdown_list_spec` | List parsing, continuation, renumbering |
| `markdown_mapping_spec` | `ftplugin/markdown.lua` bindings |
| `neotree_mapping_spec` | Neo-tree `<leader>j` and terminal-friendly `<C-j>` mapping |
| `obsidian_checkbox_spec` | Normal-mode `<Enter>` never creates checkboxes |
| `obsidian_cwd_spec` | Opening nvim in a vault root registers it without a configured path |
| `prompt_keys_spec` | Telescope prompt readline-style keys and first-press `<Esc>` close |
| `sql_align_spec` | `CREATE TABLE` column alignment and untouched multiline definitions |
| `templates_spec` | `BufNewFile` + `seed_file` templates, package/namespace detection, existing files untouched |
| `terminal_normal_mode_spec` | Terminal `<Esc>` leaves Terminal mode, normal-mode `<Esc>` reaches the running program |
| `terminal_toggle_spec` | `<C-j>` split placement, startup cwd, single buffer and focus return |

All 30 specs currently pass.

---

## Customization

**Leader**

```lua
-- init.lua
vim.g.mapleader = " "
vim.g.maplocalleader = "\\"
```

**Add a plugin** — drop a new spec file into `lua/plugins/`; it is picked up
automatically by the `{ import = "plugins" }` glob.

```lua
-- lua/plugins/my-plugin.lua
return {
  "author/my-plugin.nvim",
  event = "VeryLazy",
  opts = {},
}
```

**Formatters** — `lua/plugins/conform.lua` owns the per-filetype list;
`lua/config/indent_sync.lua` keeps the buffer's indent settings equal to what
the formatter will produce, so typing and saving never disagree.

| Filetypes | Formatter | Indent source |
| :-- | :-- | :-- |
| `c`, `cpp`, `objc`, `objcpp` | `clang_format` (fallback: clangd) | `.clang-format` (`clang-format --dump-config`), else buffer/global |
| `javascript`, `typescript`, `*react`, `html`, `htmlangular`, `css`, `scss`, `less`, `json`, `jsonc`, `yaml` | `prettier` | prettier config (JSON or `resolveConfig`), else buffer/global |
| `lua` | `stylua` | `stylua.toml` |
| `kotlin` | `ktlint` | `.editorconfig` (built-in Neovim support) |
| `go` | LSP fallback (`gopls`) | gofmt standard: tabs, tabstop 4 |
| `rust` | LSP fallback (`rust-analyzer`) | `rustfmt.toml`, else 4 spaces |
| `java` | LSP fallback (`jdtls`) | jdtls / project settings |
| `sql` | `sqlfluff` → `sql_align` | buffer/global (SQL has no indent resolver) |

Precedence: project formatter config → `.editorconfig` → global 4 spaces.
When a project config exists the formatter gets no indent arguments (it reads
its own config); otherwise the arguments are generated from the buffer
options, so both sides use the same width. Every resolver is wrapped in
`pcall` with timeouts, and failures fall back to the current buffer options —
a bad or missing config never blocks editing or saving. Markdown is
intentionally excluded so Prettier cannot re-wrap prose.

Conform runs on save for every listed filetype, with longer timeouts for Java,
Kotlin and SQL. `sqlfluff` uses `require_cwd = false` so the global
`~/.config/sqlfluff/.sqlfluff` configuration works even when the project has no
local config. `sql_align` runs after `sqlfluff` and only aligns single-line
columns in `CREATE TABLE` blocks.

**Line width** — 120 columns by default, still project-first:

| Language | Behaviour |
| :-- | :-- |
| C/C++ no project config | `ColumnLimit: 120` |
| Prettier | `--print-width 120` unless the project config sets `printWidth` |
| Rust | `max_width=120` unless `rustfmt.toml` sets `max_width` |
| Java | jdtls default is already 120; project settings untouched |
| Go / Kotlin | gofmt and ktlint do not reflow lines |
| SQL | `sqlfluff` rules; no width override from this config |

**Lombok** — resolved in this order: `./lib/lombok.jar` in the current project
→ `~/.config/nvim/lib/lombok.jar` → the jar bundled with jdtls.

**Obsidian vaults** — the `workspaces` table in `lua/plugins/obsidian.lua`
points at personal paths; replace them with your own. A vault opened as the
current directory is added automatically when it contains `.obsidian/`.

**DB detection** — add or reorder adapters in
`lua/config/db/adapters/init.lua`. Each adapter exposes `detect(root)` and
returns `{ kind, dsn, source }` or `nil`; detection failures are isolated. Use
`:DbDetectInfo` to verify what was found and `:DbDetectRefresh` after changing
project config.

---

## Notes & Caveats

- **JDK path is hardcoded** in `ftplugin/java.lua`
  (`/usr/lib/jvm/java-21-openjdk`) and in the Kotlin LSP environment. Change it
  for your machine.
- **Kotlin LSP expects `/opt/android-sdk`** in `lua/plugins/mason.lua`.
- **`lazy-lock.json` is gitignored**, so plugin versions are not pinned across
  machines.
- **`lib/lombok.jar` is committed** to give jdtls a Lombok agent even when a
  project ships none.
- **`clipboard=unnamedplus` requires a clipboard provider** (`xclip` or
  `wl-clipboard`); without one, system-clipboard yanks may fail.
- **Formatting runs on save** for non-Markdown filetypes. Use `:noautocmd w` or
  disable `format_on_save` locally if you need to write without formatting.
- **SQL detection reads project files** but never writes them. Passwords are
  kept in memory and masked in `:DbDetectInfo`; `postgres_lsp` captures its
  environment at first start, so restart/refresh after changing the DSN.
- Without a detected SQL connection, SQL LSP does not attach; snippets and
  static PostgreSQL types are the fallback.
- Some comments in the Lua sources are in Turkish.
