require("neo-tree").setup({
  log_level = "warn",
  close_if_last_window = true,
  window = { width = 35 },
  filesystem = {
    follow_current_file = { enabled = true },
    use_libuv_file_watcher = true,
    group_empty_dirs = true,
    hijack_netrw_behavior = "open_default",
    filtered_items = { hide_dotfiles = true, hide_gitignored = true },
  },
})

vim.keymap.set("n", "<C-e>", "<Cmd>Neotree toggle<CR>", { desc = "File tree" })
