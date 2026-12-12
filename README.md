# wsl-ubuntu dotfiles

Zsh, Neovim and Yazi for Ubuntu on WSL: Oh My Zsh, Powerlevel10k, vi mode,
plugins, and the same Neovim and Yazi configs as my Hyprland dotfiles.

## Install

```bash
git clone https://github.com/DaniilKalts/wsl-ubuntu-dotfiles.git ~/projects/wsl-ubuntu
cd ~/projects/wsl-ubuntu
./install.sh
```

The script:

- installs the apt packages (zsh, stow, ripgrep, fd, fzf, eza, wl-clipboard,
  Yazi's previewers: ffmpegthumbnailer, poppler-utils, resvg, 7zip, jq, file,
  and the compilers and runtimes: gcc, Node, Python, Go, Java)
- stows the dotfiles: `home/*` into `~`, `config/*` into `~`, `bin` into
  `~/.local/bin` (real files in the way are backed up as `*.bak.<time>`)
- installs Oh My Zsh, Powerlevel10k and the plugins
- installs the pinned tree-sitter CLI and Neovim 0.13.0 into `~/.local/opt`
  (linked in `~/.local/bin`), installs the plugins from `nvim-pack-lock.json`,
  builds the Tree-sitter parsers and installs the language servers
- installs the pinned Yazi v26.9.1 (`yazi` and `ya`) into `~/.local/opt`,
  linked in `~/.local/bin`; Ubuntu has no `yazi` package
- sets zsh as the default shell

Rerun it to update everything.

Then run `wsl --shutdown` from Windows, reopen Ubuntu, and set a Nerd Font such as [MesloLGS NF](https://github.com/romkatv/powerlevel10k#meslo-nerd-font-patched-for-powerlevel10k) in Windows Terminal.

Keep the repo where you cloned it: the dotfiles are symlinks into it.

## Layout

```
home/zsh/                 .zshrc, .p10k.zsh          -> ~
config/nvim/.config/nvim  Neovim config              -> ~/.config/nvim
config/yazi/.config/yazi  Yazi config                -> ~/.config/yazi
bin/                      install-neovim.sh,         -> ~/.local/bin
                          install-tree-sitter.sh,
                          install-yazi.sh
```

## Neovim

A minimal config on Neovim's built-in features: four plugins (neo-tree,
lualine, snacks picker, Dracula theme), plus native tabs, terminal, Tree-sitter and LSP for Go, SQL, YAML and XML. See
[its README](config/nvim/.config/nvim/README.md) for keys and languages.
Everything is frozen: Neovim 0.13.0, tree-sitter, the plugins
(`nvim-pack-lock.json`), the parsers, and the language servers (fixed versions
in `install.sh`). Nothing updates by itself. Ubuntu's own `neovim` package is
removed so an older Neovim can never load this config.
The clipboard is shared with Windows through WSLg (`wl-clipboard`).
Icons in the file tree and tab bar need a Nerd Font in Windows Terminal.

## Yazi

`Ctrl+E` opens Yazi from the prompt. `l` enters a directory and `h` goes
back. `Enter` on a directory quits Yazi and cds the shell into it; `Enter`
on a file opens it in Neovim. `q` quits and leaves the shell where it was.
Yazi has no built-in key that acts differently on directories and files, so
`Enter` runs a small local plugin, `plugins/enter-cd.yazi`, which checks the
hovered item and either enters and quits (Yazi then writes that directory to
the cwd file the `Ctrl+E` widget reads) or opens the file.
The theme is the [Dracula flavor](https://github.com/yazi-rs/flavors), pinned
in `package.toml`; `install.sh` fetches it with `ya pkg install`.

## Plugins

| Plugin | What it does |
| --- | --- |
| git | Oh My Zsh git aliases |
| [you-should-use](https://github.com/MichaelAquilina/zsh-you-should-use) | Reminds you of existing aliases |
| [zsh-autosuggestions](https://github.com/zsh-users/zsh-autosuggestions) | Suggests commands from history |
| [zsh-syntax-highlighting](https://github.com/zsh-users/zsh-syntax-highlighting) | Highlights the command line (Dracula) |
| [zsh-history-substring-search](https://github.com/zsh-users/zsh-history-substring-search) | Searches history for what you typed |
| [zsh-completions](https://github.com/zsh-users/zsh-completions) | Extra completions |

## Keybindings

| Key | Action |
| --- | --- |
| `jk` | Leave insert mode |
| `Ctrl+A` / `Alt+A` | Accept suggestion |
| `Ctrl+Y` | Accept suggestion, cursor to end |
| `Ctrl+E` | Open Yazi, cd to where you quit |
| `Up` / `Down`, `k` / `j` (normal mode) | History substring search |

## Aliases

| Alias | Command |
| --- | --- |
| `cls` | `clear` |
| `ls` / `la` / `ll` | `eza` with icons, dirs first; `la` shows hidden, `ll` is long |
| `tree` / `treea` / `treel` | `eza --tree`, same variants; `-n <depth>` limits the depth |
| `glg` | Git log graph, all branches |
| `glom` | Git log, subject lines only |
