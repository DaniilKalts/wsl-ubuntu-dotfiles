# Neovim

Minimal Neovim 0.13.0 config for backend work: Go, SQL, YAML and XML. Five
plugins: neo-tree (file tree), lualine (status bar), snacks (search picker and
start menu), mini.pairs (closing brackets and quotes) and dracula.nvim (color
scheme). Everything else is Neovim's own features plus a little Lua: tabs,
terminals and Tree-sitter highlighting.

There are no language servers and no completion plugin on purpose. A language
server has to keep up with the language (gopls with every Go release), and a
completion plugin with Neovim, so both need regular upgrades or start to break.
What is left depends only on Neovim and on parsers built for it.

The code has no comments; the reasons behind the less obvious parts are here.

## Layout

```
init.lua                    loads lua/config/* in order
after/ftplugin/go.lua       Go: tabs shown 4 columns wide
after/ftplugin/markdown.lua Markdown: soft wrap at words, 2-space indent
lua/config/
  options.lua               editor options, <leader> = Space, WSL clipboard
  keymaps.lua               general keys: insert mode, windows, comments
  autocmds.lua              project-root cwd, restore cursor, yank highlight, ...
  buffers.lua               tab bar of open buffers, <Tab> <Space>1..9 <Space>w
  terminal.lua              <C-t> and <M-1>..<M-6> terminals
  treesitter.lua            Tree-sitter highlighting
  plugins.lua               the plugins, pinned to commits, installed by vim.pack
  colorscheme.lua           Dracula
  explorer.lua              neo-tree, <C-e>
  statusline.lua            lualine
  search.lua                snacks picker and start menu: <C-p> <C-g> <Space>/ <Space>m
  brackets.lua              mini.pairs, plus < in XML
nvim-pack-lock.json         the plugins' exact commits, written by vim.pack
```

`plugins.lua` runs before the files that configure the plugins, so they are
installed and on the runtime path when those files `require` them.

## Highlighting

Tree-sitter highlights Go (`.go`, `go.mod`, `go.sum`, `go.work`, templates),
SQL, YAML, XML (also XSD, XSLT, SVG), JSON, TOML, proto, Dockerfile, Makefile
and shell.

- Tree-sitter starts for every filetype that has a parser and a highlights
  query; any other filetype keeps Vim's regex syntax.
- Go strings passed to `Printf`-like and `regexp` functions are highlighted as
  format strings and regexes, and `TODO`/`FIXME` stand out in comments (the
  `printf`, `regex` and `comment` parsers).
- Files over 1 MiB (SQL dumps, logs, generated JSON) open with regex syntax
  only, because parsing them can take more memory than a small WSL VM has.
- If a parser or its queries ever stop matching Neovim (after an upgrade of
  one without the other), the file falls back to regex syntax instead of
  showing errors; rerun `install-parsers.sh` to fix it.
- Syntax that is newer than the Go parser is colored partly or not at all;
  nothing else is affected.

## Keys

`<Space>` is the leader.

| Keys | Action |
| --- | --- |
| **Files and search** | |
| `<C-e>` | file tree |
| `<C-p>` | find a file by name |
| `<C-g>` | search text in all project files |
| `<Space>/` | search text in the current file |
| `<Space>m` | toggle the start menu (new file, find, recent files, projects, quit) |
| **Buffers and windows** | |
| `<Tab>` / `<S-Tab>` | next / previous buffer |
| `<Space>1`..`9`, `<Space>0` | buffer by number, last buffer |
| `<Space>w` | close the buffer (asks to save if modified); in the terminal or tree, close the window |
| `<C-h/j/k/l>` or arrows | move between windows (`<C-h/j/k/l>` also from inside a terminal) |
| `<Space>=` / `<Space>-` | wider / narrower window |
| **Terminals** | |
| `<C-t>` | toggle the last used terminal (also from inside it) |
| `<M-1>`..`<M-6>` | toggle terminal 1..6: 1-3 along the bottom, 4-6 on the right; a second one of a kind opens beside the first |
| **Editing** | |
| `jk` | leave insert mode |
| `(` `[` `{` `"` `'` `` ` `` (and `<` in XML) | also insert the closing one; typing the closing one steps over it |
| `<BS>` / `<CR>` inside an empty pair | delete both / open an indented line between brackets |
| `<C-n>` / `<C-p>` (insert mode) | complete a word from the open buffers (built into Vim) |
| `<Esc>`, `<Space>h` | clear the search highlight |
| `<` / `>` (visual) | indent and keep the selection |
| `gcc`, `gc{motion}` | comment lines |
| `gco` / `gcO` | add a comment below / above |

- Pairs come from mini.pairs with its default settings, as in the Hyprland
  config: nothing is paired after `\`, `'` after a letter stays alone
  (`don't`), and a bracket typed in front of a word is paired too. `<` is added
  for XML files only: in Go, SQL and shell it is a comparison, a channel arrow
  or a redirect. snacks turns mini.pairs off in its search boxes.
- `<C-m>` would be the natural start-menu key, but most terminals send the same
  byte for `<C-m>` and `<CR>`, so mapping it takes over Enter everywhere.
- `<Tab>` and `<C-i>` are the same byte in most terminals too, so with
  `<Tab>` cycling buffers, `<C-i>` (jump forward) only works in terminals that
  send it distinctly; `<C-i>` is mapped to itself for those.

## Versions

Nothing updates by itself; every version is fixed in this repo.

| What | Pinned in | Installed by |
| --- | --- | --- |
| Neovim | `bin/install-neovim.sh` | the same script |
| Plugins | `lua/config/plugins.lua`, `nvim-pack-lock.json` | `bin/install-neovim.sh` (starts Neovim once) |
| tree-sitter CLI | `bin/install-tree-sitter.sh` | the same script |
| Parsers | `bin/install-parsers.sh` (a commit of nvim-treesitter) | the same script |

- `install-parsers.sh` clones nvim-treesitter at its pinned commit, builds the
  parsers with it into `~/.local/share/nvim/site` and deletes the clone;
  nvim-treesitter itself is not a plugin here. It rebuilds only parsers that are
  missing or whose pinned revision changed. It copies the queries (highlights,
  folds, ...) from the clone on every run, because nvim-treesitter only
  symlinks them, and the links would point into the deleted clone and leave
  every parser without highlighting. It builds one parser at a time: the
  largest, SQL, peaks at about 350 MB in gcc, and nvim-treesitter's default
  runs every build at once.

To upgrade a plugin: change its commit in `plugins.lua`, `:restart`, then
`:packupdate <name>`, review and confirm with `:write`, and commit the updated
`nvim-pack-lock.json`.

To upgrade the parsers: set `NVIM_TREESITTER_COMMIT` in `install-parsers.sh`
to the latest commit of nvim-treesitter's `main` branch
(`git ls-remote https://github.com/nvim-treesitter/nvim-treesitter main`) and
rerun the script. nvim-treesitter supports only the latest stable Neovim and
needs a recent tree-sitter CLI (see its README's requirements), so upgrade
those first when it asks for newer ones.
