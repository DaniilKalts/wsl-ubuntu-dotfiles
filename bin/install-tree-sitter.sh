#!/usr/bin/env bash
set -euo pipefail

TS_VERSION="v0.26.13"
TS_SHA256="1b781c0dc1dfefea44b5db2ec2a58440fe9d006856c3f5b3fd9a17119d1138a2"

dir="$HOME/.local/opt/tree-sitter-$TS_VERSION"
link="$HOME/.local/bin/tree-sitter"

if [[ ! -x "$dir/tree-sitter" ]]; then
    tmp="$(mktemp -d)"
    trap 'rm -rf "$tmp"' EXIT

    echo "Downloading tree-sitter $TS_VERSION..."
    curl -fL --progress-bar -o "$tmp/tree-sitter.zip" \
        "https://github.com/tree-sitter/tree-sitter/releases/download/$TS_VERSION/tree-sitter-cli-linux-x64.zip"
    echo "$TS_SHA256  $tmp/tree-sitter.zip" | sha256sum --check --quiet

    unzip -q "$tmp/tree-sitter.zip" -d "$tmp/out"
    bin="$(find "$tmp/out" -type f -name tree-sitter | head -1)"
    [[ -n "$bin" ]] || { echo "tree-sitter binary not found in the archive" >&2; exit 1; }
    mkdir -p "$dir"
    install -m 755 "$bin" "$dir/tree-sitter"
fi

mkdir -p "$(dirname "$link")"
ln -sfn "$dir/tree-sitter" "$link"
echo "$link -> $("$link" --version)"
