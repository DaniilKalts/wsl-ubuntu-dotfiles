require("dracula").setup({
  show_end_of_buffer = false,
  transparent_bg = false,
  italic_comment = true,
  overrides = function(colors)
    return {
      NeoTreeTitleBar = { bg = colors.purple, fg = colors.menu },
      NeoTreeFileIcon = { fg = colors.purple },
      NeoTreeDirectoryIcon = { fg = colors.purple },
      NeoTreeDirectoryName = { fg = colors.purple },
      NeoTreeCursorLine = { bg = colors.selection },

      SnacksDashboardHeader = { fg = colors.purple },
      SnacksDashboardFooter = { fg = colors.fg },
      SnacksDashboardIcon = { fg = colors.green },
      SnacksDashboardDesc = { fg = colors.green },
      SnacksDashboardKey = { fg = colors.orange },
    }
  end,
})

vim.cmd.colorscheme("dracula")
