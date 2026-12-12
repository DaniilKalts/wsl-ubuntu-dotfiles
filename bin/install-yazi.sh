#!/usr/bin/env bash
set -euo pipefail

YAZI_VERSION="v26.9.1"
YAZI_SHA256="a02fe91d3304294048c681f010f1100856872a4e98ecf6927328e888d40a6ad2"

dir="$HOME/.local/opt/yazi-$YAZI_VERSION"
bin_dir="$HOME/.local/bin"

if [[ ! -x "$dir/yazi" || ! -x "$dir/ya" ]]; then
    tmp="$(mktemp -d)"
    trap 'rm -rf "$tmp"' EXIT

    echo "Downloading Yazi $YAZI_VERSION..."
    curl -fL --progress-bar -o "$tmp/yazi.zip" \
        "https://github.com/sxyazi/yazi/releases/download/$YAZI_VERSION/yazi-x86_64-unknown-linux-gnu.zip"
    echo "$YAZI_SHA256  $tmp/yazi.zip" | sha256sum --check --quiet

    unzip -q "$tmp/yazi.zip" -d "$tmp/out"
    mkdir -p "$dir"
    install -m 755 "$tmp/out/yazi-x86_64-unknown-linux-gnu/yazi" "$dir/yazi"
    install -m 755 "$tmp/out/yazi-x86_64-unknown-linux-gnu/ya" "$dir/ya"
fi

mkdir -p "$bin_dir"
ln -sfn "$dir/yazi" "$bin_dir/yazi"
ln -sfn "$dir/ya" "$bin_dir/ya"
echo "$bin_dir/yazi -> $("$bin_dir/yazi" --version | awk '/Version/ {print $2; exit}')"

echo "Installing the flavor pinned in package.toml..."
"$bin_dir/ya" pkg install
