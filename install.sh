#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

STEP=0
TOTAL="$(grep -c '^header "' "${BASH_SOURCE[0]}")"

header() { STEP=$((STEP + 1)); echo; echo "[$STEP/$TOTAL] $1"; }
log()    { echo "  $1"; }
die()    { echo "error: $1" >&2; exit 1; }

# Clone a repo, or fast-forward it if it is already there.
clone_or_pull() {
    local url="$1" dest="$2" name="$3"
    if [[ -d "$dest/.git" ]]; then
        log "$name: updating"
        git -C "$dest" pull --quiet --ff-only || log "$name: update failed, keeping current version"
    else
        log "$name: installing"
        git clone --quiet --depth 1 "$url" "$dest"
    fi
}

# Symlink a repo file into $HOME, backing up a real file that is in the way.
link() {
    local src="$1" dst="$2"
    if [[ -L "$dst" ]]; then
        rm -f "$dst"
    elif [[ -e "$dst" ]]; then
        log "backup: $dst"
        mv "$dst" "$dst.bak.$(date +%s)"
    fi
    ln -s "$src" "$dst"
    log "$dst -> $src"
}

[[ "${EUID:-$(id -u)}" -eq 0 ]] && die "do not run as root"
command -v apt-get &>/dev/null || die "apt-get not found (Ubuntu only)"
command -v sudo &>/dev/null || die "sudo not found"

# Update this repo first and restart with the new script if it changed.
# Skipped when the repo has no upstream branch.
if [[ -z "${WSL_UBUNTU_UPDATED:-}" ]] && git -C "$SCRIPT_DIR" rev-parse '@{u}' &>/dev/null; then
    echo "Updating $SCRIPT_DIR"
    old="$(git -C "$SCRIPT_DIR" rev-parse HEAD)"
    git -C "$SCRIPT_DIR" pull --quiet --ff-only || log "update failed, using local version"
    if [[ "$(git -C "$SCRIPT_DIR" rev-parse HEAD)" != "$old" ]]; then
        WSL_UBUNTU_UPDATED=1 exec bash "$SCRIPT_DIR/install.sh" "$@"
    fi
fi

header "Installing Packages"

sudo apt-get update
sudo apt-get install -y zsh git curl

# Link before installing Oh My Zsh: with KEEP_ZSHRC=yes it keeps our .zshrc
# instead of writing its own template, which we would then have to back up.
header "Linking Dotfiles"

link "$SCRIPT_DIR/home/zsh/.zshrc" "$HOME/.zshrc"
link "$SCRIPT_DIR/home/zsh/.p10k.zsh" "$HOME/.p10k.zsh"

header "Setting Up Oh My Zsh"

# Set explicitly: a value exported by an existing zsh session would mislead the installer.
export ZSH="$HOME/.oh-my-zsh"

if [[ -d "$ZSH/.git" ]]; then
    log "Oh My Zsh: updating"
    git -C "$ZSH" pull --quiet --ff-only || log "Oh My Zsh: update failed, keeping current version"
elif [[ -d "$ZSH" ]]; then
    die "$ZSH exists but is not a git repo; remove it and rerun"
else
    # Download first: sh -c "$(curl ...)" would run an empty script if curl failed.
    omz_installer="$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" \
        || die "failed to download Oh My Zsh installer"
    RUNZSH=no CHSH=no KEEP_ZSHRC=yes sh -c "$omz_installer" "" --unattended
fi

header "Installing Theme and Plugins"

ZSH_CUSTOM="$ZSH/custom"
clone_or_pull "https://github.com/romkatv/powerlevel10k.git" \
    "$ZSH_CUSTOM/themes/powerlevel10k" "Powerlevel10k"

ZSH_PLUGINS=(
    "zsh-users/zsh-syntax-highlighting"
    "zsh-users/zsh-autosuggestions"
    "zsh-users/zsh-completions"
    "zsh-users/zsh-history-substring-search"
    "MichaelAquilina/zsh-you-should-use:you-should-use"
)

for plugin in "${ZSH_PLUGINS[@]}"; do
    repo="${plugin%%:*}"
    name="${repo##*/}"
    [[ "$plugin" == *:* ]] && name="${plugin##*:}"
    clone_or_pull "https://github.com/$repo.git" "$ZSH_CUSTOM/plugins/$name" "$name"
done

header "Setting Default Shell"

ZSH_PATH="$(command -v zsh)"
if [[ "$(getent passwd "$USER" | cut -d: -f7)" != "$ZSH_PATH" ]]; then
    sudo chsh -s "$ZSH_PATH" "$USER"
    log "default shell: $ZSH_PATH"
else
    log "default shell: already zsh"
fi

cat <<'EOF'

Done. Next steps:
  1. Restart WSL: run `wsl --shutdown` in Windows, then reopen Ubuntu
  2. Set a Nerd Font (e.g. MesloLGS NF) in Windows Terminal
  3. Optional: run `p10k configure`
EOF
