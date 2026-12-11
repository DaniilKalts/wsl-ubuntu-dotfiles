# wsl-ubuntu dotfiles

Zsh setup for Ubuntu on WSL: Oh My Zsh, Powerlevel10k and plugins.

## Install

```bash
git clone <this-repo> ~/projects/wsl-ubuntu
cd ~/projects/wsl-ubuntu
./install.sh
```

The script:

1. Installs `zsh`, `git` and `curl` with apt.
2. Symlinks `home/zsh/.zshrc` and `home/zsh/.p10k.zsh` into `~` (existing files are backed up as `*.bak.<timestamp>`).
3. Installs or updates Oh My Zsh in `~/.oh-my-zsh`.
4. Clones or updates Powerlevel10k and the plugins in `~/.oh-my-zsh/custom`.
5. Makes zsh the default shell.

The symlinks point into this repo, so keep the repo where you cloned it.
On first launch Powerlevel10k downloads its small `gitstatusd` helper, which needs internet.

Run it again at any time to update: it pulls this repo (if it has an upstream branch), upgrades the apt packages, updates Oh My Zsh, Powerlevel10k and the plugins, and relinks the dotfiles.

Afterwards, run `wsl --shutdown` from Windows and reopen Ubuntu.

## Font

Powerlevel10k needs a Nerd Font for its icons. Install
[MesloLGS NF](https://github.com/romkatv/powerlevel10k#meslo-nerd-font-patched-for-powerlevel10k)
on Windows and pick it in Windows Terminal under Settings → Ubuntu → Appearance → Font face.

## Plugins

| Plugin | What it does |
| --- | --- |
| git | Oh My Zsh git aliases (`g`, `gst`, `gco`, …) |
| [you-should-use](https://github.com/MichaelAquilina/zsh-you-should-use) | Reminds you when an alias exists for what you typed |
| [zsh-autosuggestions](https://github.com/zsh-users/zsh-autosuggestions) | Suggests commands from history as you type |
| [zsh-syntax-highlighting](https://github.com/zsh-users/zsh-syntax-highlighting) | Colors the command line (Dracula palette) |
| [zsh-history-substring-search](https://github.com/zsh-users/zsh-history-substring-search) | Up/Down search history for what you typed |
| [zsh-completions](https://github.com/zsh-users/zsh-completions) | Extra completion definitions |

## Keybindings

Vi mode is on.

| Key | Action |
| --- | --- |
| `jk` | Leave insert mode |
| `Ctrl+A` / `Alt+A` | Accept suggestion |
| `Ctrl+Y` | Accept the whole suggestion, cursor to end of line |
| `Up` / `Down` | Search history for what you typed |
| `k` / `j` (normal mode) | Search history for what you typed |

## Aliases

| Alias | Command |
| --- | --- |
| `cls` | `clear` |
| `glg` | Pretty git log graph of all branches |
| `glom` | Git log, subject lines only |
