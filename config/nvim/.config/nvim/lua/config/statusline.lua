require("lualine").setup({
  options = { theme = "dracula", globalstatus = false },
  sections = {
    lualine_a = { { "mode", separator = { left = "" } } },
    lualine_b = { "filename", "branch" },
    lualine_c = { "diagnostics" },
    lualine_x = { "lsp_status", "encoding", "fileformat" },
    lualine_y = { "filetype", "progress" },
    lualine_z = { { "location", separator = { right = "" } } },
  },
  inactive_sections = {
    lualine_a = { "filename" },
    lualine_b = {},
    lualine_c = {},
    lualine_x = {},
    lualine_y = {},
    lualine_z = { "location" },
  },
})
