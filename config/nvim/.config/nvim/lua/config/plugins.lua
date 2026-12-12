local function gh(repo, commit) return { src = "https://github.com/" .. repo, version = commit } end

vim.pack.add({
  gh("Mofiqul/dracula.nvim", "ae752c13e95fb7c5f58da4b5123cb804ea7568ee"),
  gh("nvim-lua/plenary.nvim", "74b06c6c75e4eeb3108ec01852001636d85a932b"),
  gh("MunifTanjim/nui.nvim", "de740991c12411b663994b2860f1a4fd0937c130"),
  gh("nvim-tree/nvim-web-devicons", "c72328a5494b4502947a022fe69c0c47e53b6aa6"),
  gh("nvim-neo-tree/neo-tree.nvim", "1a14083046d96e88e361d1da00761c40d45012f3"),
  gh("nvim-lualine/lualine.nvim", "a905eeebc4e63fdc48b5135d3bf8aea5618fb21c"),
  gh("folke/snacks.nvim", "e620d0144be6c3fba16026e94a98d4a56d56f1d1"),
  gh("nvim-mini/mini.pairs", "4a014143fcb4e9df26198ccb3ecff3b9e77a048c"),
})
