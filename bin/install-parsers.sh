#!/usr/bin/env bash
set -euo pipefail

NVIM_TREESITTER_COMMIT="4916d6592ede8c07973490d9322f187e07dfefac"
PARSERS=(
    go gomod gosum gowork gotmpl
    sql yaml xml dtd json toml proto dockerfile make bash
    comment printf regex
)

queries="${XDG_DATA_HOME:-$HOME/.local/share}/nvim/site/queries"

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

echo "Fetching nvim-treesitter ${NVIM_TREESITTER_COMMIT:0:7}..."
git clone --quiet --filter=blob:none https://github.com/nvim-treesitter/nvim-treesitter.git "$tmp"
git -C "$tmp" checkout --quiet "$NVIM_TREESITTER_COMMIT"

echo "Building ${#PARSERS[@]} parsers..."
nvim -u NONE --cmd "set rtp^=$tmp" -l /dev/stdin "${PARSERS[@]}" <<'EOF'
local ts = require("nvim-treesitter")
local parsers = { unpack(arg) }
local opts = { max_jobs = 1 }
ts.setup({})
local ok = ts.install(parsers, opts):wait(1800000) and ts.update(parsers, opts):wait(1800000)
if not ok then os.exit(1) end
EOF

mkdir -p "$queries"
for lang in "${PARSERS[@]}"; do
    rm -rf "${queries:?}/$lang"
    cp -r "$tmp/runtime/queries/$lang" "$queries/$lang"
done
echo "$queries: queries for ${PARSERS[*]}"
