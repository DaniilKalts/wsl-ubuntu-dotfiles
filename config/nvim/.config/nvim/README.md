# Neovim

Minimal Neovim 0.13.0 config for backend work (Go, SQL, YAML, XML). Four
plugins: neo-tree (file tree), lualine (status bar), snacks (its search
picker and start menu) and dracula.nvim (color scheme). Everything else is built into Neovim. Starts in about 30 ms.

## Layout

```
init.lua                    loads everything below
after/ftplugin/go.lua       Go buffers: tabs, shown 4 columns wide
after/ftplugin/markdown.lua Markdown buffers: soft wrap at words
lua/config/
  options.lua               editor options, <leader> = Space
  keymaps.lua               general mappings
  diagnostics.lua           how errors are shown, ]e [e and <Space>e
  autocmds.lua              project-root cwd, restore cursor, yank highlight, ...
  buffers.lua               tab bar of open buffers, <Tab>, <Space>1..9, <Space>w
  terminal.lua              <C-t> terminal
  languages.lua             Tree-sitter highlighting, LSP, completion, Go format on save
  plugins.lua               installs the plugins with vim.pack, pinned to commits
  colorscheme.lua           Dracula color scheme
  explorer.lua              neo-tree, <C-e>
  statusline.lua            lualine status bar
  search.lua                snacks picker and start menu: <C-p>, <C-g>, <Space>/, <C-m>
nvim-pack-lock.json         the plugins' exact commits
```

## Languages

| Files | Highlighting | Language server |
| --- | --- | --- |
| Go (`.go`, `go.mod`, `go.work`, templates) | Tree-sitter | gopls (with staticcheck) |
| SQL | Tree-sitter | sqls |
| YAML | Tree-sitter | yaml-language-server (schemas from schemastore.org) |
| XML, XSD, XSLT, SVG | Tree-sitter | lemminx |
| JSON, TOML, proto, Dockerfile, Makefile, shell | Tree-sitter | none |

- Saving a Go file sorts and fixes imports and formats it (gopls, like goimports).
- A server starts only if its binary is on `PATH`; `install.sh` puts them all in
  `~/.local/bin`.
- Completion pops up as you type: `<C-j>` `<C-k>` move, `<CR>` accepts,
  `<C-Space>` opens it.

## Keys

| Keys | Action |
| --- | --- |
| `<C-e>` | file tree |
| `<C-p>` | find a file by name |
| `<C-g>` | search text in all project files |
| `<Space>/` | search text in the current file |
| `<C-m>` | toggle the start menu (new file, find, recent files, projects, quit) |
| `<C-t>` | toggle the terminal (works from inside it too) |
| `<Tab>` / `<S-Tab>`, `<Space>1`..`9`, `<Space>0` | next / previous buffer, buffer by number, last buffer |
| `<Space>w` | close the buffer (asks to save if modified); closes the window in the terminal or tree |
| `<C-h/j/k/l>` or arrows | move between windows |
| `<M-=>` / `<M-->` | taller / shorter window |
| `gd` / `<Space>d` | go to definition |
| `grr` / `<Space>R` | references |
| `gri` / `<Space>I` | implementations |
| `grt` / `<Space>D` | type definition |
| `K` / `<Space>i` | documentation |
| `grn` / `<Space>r` | rename |
| `gra` | code action |
| `]d` `[d`, `]e` `[e` | next/previous diagnostic, error; `<Space>e` shows the full message |
| `gcc`, `gc{motion}`, `gco` `gcO` | comment lines; add a comment below / above |

## Versions

- **Neovim** is fixed in `bin/install-neovim.sh`.
- **Plugins** (neo-tree with plenary, nui and web-devicons; lualine; snacks;
  dracula.nvim)
  are pinned to commits in `lua/config/plugins.lua` and `nvim-pack-lock.json`.
- **Parsers** are built once by `install.sh` with a throwaway, pinned
  nvim-treesitter and live in `~/.local/share/nvim/site`.
- **Language servers** have fixed versions in `install.sh`.

To upgrade a plugin: change its commit in `plugins.lua`, restart, then
`:packupdate ++offline <name>` and confirm with `:write`.
