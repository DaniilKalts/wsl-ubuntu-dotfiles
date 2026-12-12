#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

STEP=0
TOTAL="$(grep -c '^header "' "${BASH_SOURCE[0]}")"

header() { STEP=$((STEP + 1)); echo; echo "[$STEP/$TOTAL] $1"; }
log()    { echo "  $1"; }
die()    { echo "error: $1" >&2; exit 1; }

run_pinned() { bash "$SCRIPT_DIR/bin/$1" || log "$1 failed; run it again later"; }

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

backup() {
    local path="$1" dest
    dest="$path.bak.$(date +%s)"
    log "backup: $path -> $dest"
    mv "$path" "$dest"
}

in_repo() { [[ "$(realpath -m "$1")" == "$SCRIPT_DIR"/* ]]; }

stow_package() {
    local base="$1" name="$2" target="$3" path
    log "$name -> $target"
    mkdir -p "$target"

    for path in "$base/$name"/.config/*/; do
        [[ -d "$path" ]] || continue
        path="$target/.config/$(basename "$path")"
        if [[ -d "$path" && ! -L "$path" ]] && ! in_repo "$path"; then
            backup "$path"
        fi
    done

    while IFS= read -r path; do
        path="$target/$path"
        if [[ -L "$path" ]]; then
            if [[ "$(readlink "$path")" == /* ]] && in_repo "$path"; then
                rm -f "$path"
            fi
        elif [[ -e "$path" ]] && ! in_repo "$path"; then
            backup "$path"
        fi
    done < <(cd "$base/$name" && find . -type f -printf '%P\n')

    stow --restow -t "$target" -d "$base" "$name" || log "$name: stow reported conflicts, see above"
}

[[ "${EUID:-$(id -u)}" -eq 0 ]] && die "do not run as root"
command -v apt-get &>/dev/null || die "apt-get not found (Ubuntu only)"
command -v sudo &>/dev/null || die "sudo not found"

if [[ -z "${WSL_UBUNTU_UPDATED:-}" ]] && git -C "$SCRIPT_DIR" rev-parse '@{u}' &>/dev/null; then
    echo "Updating $SCRIPT_DIR"
    old="$(git -C "$SCRIPT_DIR" rev-parse HEAD)"
    git -C "$SCRIPT_DIR" pull --quiet --ff-only || log "update failed, using local version"
    if [[ "$(git -C "$SCRIPT_DIR" rev-parse HEAD)" != "$old" ]]; then
        WSL_UBUNTU_UPDATED=1 exec bash "$SCRIPT_DIR/install.sh" "$@"
    fi
fi

export PATH="$HOME/.local/bin:$PATH"
mkdir -p "$HOME/.config" "$HOME/.local/bin"

header "Installing Packages"

APT_PACKAGES=(
    zsh git curl stow unzip

    ripgrep fd-find fzf eza bat wl-clipboard

    ffmpegthumbnailer poppler-utils resvg 7zip jq file

    build-essential nodejs npm python3 python3-pip python3-venv
    golang-go default-jdk-headless shellcheck
)

sudo apt-get update
sudo apt-get install -y "${APT_PACKAGES[@]}"

ln -sfn "$(command -v fdfind)" "$HOME/.local/bin/fd"
ln -sfn "$(command -v batcat)" "$HOME/.local/bin/bat"
log "fd -> fdfind, bat -> batcat"

header "Stowing Dotfiles"

for group in config home; do
    for package in "$SCRIPT_DIR/$group"/*/; do
        stow_package "$SCRIPT_DIR/$group" "$(basename "$package")" "$HOME"
    done
done
stow_package "$SCRIPT_DIR" bin "$HOME/.local/bin"

header "Setting Up Oh My Zsh"

export ZSH="$HOME/.oh-my-zsh"

if [[ -d "$ZSH/.git" ]]; then
    log "Oh My Zsh: updating"
    git -C "$ZSH" pull --quiet --ff-only || log "Oh My Zsh: update failed, keeping current version"
elif [[ -d "$ZSH" ]]; then
    die "$ZSH exists but is not a git repo; remove it and rerun"
else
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

header "Setting Up Neovim"

if dpkg -s neovim &>/dev/null; then
    log "removing Ubuntu's neovim package"
    sudo apt-get remove -y neovim neovim-runtime
fi

run_pinned install-neovim.sh
run_pinned install-tree-sitter.sh
run_pinned install-parsers.sh

header "Setting Up Yazi"

run_pinned install-yazi.sh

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
