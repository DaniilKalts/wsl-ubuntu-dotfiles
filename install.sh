#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

STEP=0
TOTAL="$(grep -c '^header "' "${BASH_SOURCE[0]}")"

header() { STEP=$((STEP + 1)); echo; echo "[$STEP/$TOTAL] $1"; }
log()    { echo "  $1"; }
die()    { echo "error: $1" >&2; exit 1; }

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

header "Installing Packages"

APT_PACKAGES=(
    zsh git curl stow

    ripgrep fd-find fzf eza bat unzip

    wl-clipboard

    ffmpegthumbnailer poppler-utils resvg 7zip jq file

    build-essential libicu-dev nodejs npm python3 python3-pip python3-venv
    golang-go default-jdk-headless shellcheck
)

sudo apt-get update
sudo apt-get install -y "${APT_PACKAGES[@]}"

header "Stowing Dotfiles"

mkdir -p "$HOME/.config" "$HOME/.local/bin"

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

export PATH="$HOME/.local/bin:$PATH"

if command -v fdfind &>/dev/null; then
    ln -sfn "$(command -v fdfind)" "$HOME/.local/bin/fd"
fi
if command -v batcat &>/dev/null; then
    ln -sfn "$(command -v batcat)" "$HOME/.local/bin/bat"
fi

log "installing the pinned tree-sitter CLI (builds Neovim's parsers)"
bash "$SCRIPT_DIR/bin/install-tree-sitter.sh" \
    || log "tree-sitter install failed; run bin/install-tree-sitter.sh again later"

if dpkg -s neovim &>/dev/null; then
    log "removing Ubuntu's neovim package"
    sudo apt-get remove -y neovim neovim-runtime
fi

log "installing the pinned Neovim release"
if bash "$SCRIPT_DIR/bin/install-neovim.sh"; then
    NVIM="$HOME/.local/bin/nvim"

    log "installing plugins at the commits in nvim-pack-lock.json"
    "$NVIM" --headless +qa || log "plugin install failed; open Neovim to finish it"
    echo

    log "building Tree-sitter parsers with a throwaway pinned nvim-treesitter"
    ts_dir="$(mktemp -d)"
    if git clone --quiet --filter=blob:none https://github.com/nvim-treesitter/nvim-treesitter.git "$ts_dir" \
        && git -C "$ts_dir" checkout --quiet 4916d6592ede8c07973490d9322f187e07dfefac; then
        "$NVIM" --headless -u NONE --cmd "set rtp^=$ts_dir" \
            +'lua require("nvim-treesitter").setup({}); require("nvim-treesitter").install({ "go", "gomod", "gosum", "gowork", "gotmpl", "sql", "yaml", "xml", "dtd", "json", "toml", "proto", "dockerfile", "make", "bash" }):wait(1800000)' \
            +qa || log "some parsers failed to build"
        echo
    else
        log "could not fetch nvim-treesitter; parsers not built"
    fi
    rm -rf "$ts_dir"

    log "installing language servers into ~/.local/bin"
    GOBIN="$HOME/.local/bin" go install golang.org/x/tools/gopls@v0.24.0 || log "gopls install failed"
    GOBIN="$HOME/.local/bin" go install github.com/sqls-server/sqls@v0.2.48 || log "sqls install failed"
    npm install -g --prefix "$HOME/.local" yaml-language-server@2.0.0 || log "yaml-language-server install failed"

    lemminx_dir="$(mktemp -d)"
    lemminx_url="https://github.com/redhat-developer/vscode-xml/releases/download/0.31.0/lemminx-linux-x86_64.zip"
    if curl -fsSL -o "$lemminx_dir/lemminx.zip" "$lemminx_url" \
        && unzip -q "$lemminx_dir/lemminx.zip" -d "$lemminx_dir" \
        && echo "2d9ddcc3b3175972bbcfa2d107c92c33d27256e8b8380465d15276d68b21d916  $lemminx_dir/lemminx-linux-x86_64" | sha256sum -c --quiet; then
        install -m 755 "$lemminx_dir/lemminx-linux-x86_64" "$HOME/.local/bin/lemminx"
    else
        log "lemminx install failed"
    fi
    rm -rf "$lemminx_dir"
else
    log "Neovim install failed; run bin/install-neovim.sh again later"
fi

header "Setting Up Yazi"

log "installing the pinned Yazi release"
bash "$SCRIPT_DIR/bin/install-yazi.sh" \
    || log "Yazi install failed; run bin/install-yazi.sh again later"

log "installing the pinned Yazi flavor"
"$HOME/.local/bin/ya" pkg install \
    || log "Yazi flavor install failed; run ya pkg install again later"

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
