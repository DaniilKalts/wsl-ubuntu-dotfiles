local exclude = { "node_modules", "vendor" }

local header = table.concat({
  "███╗   ██╗ ███████╗ ██████╗  ██╗   ██╗ ██╗ ███╗   ███╗",
  "████╗  ██║ ██╔════╝██╔═══██╗ ██║   ██║ ██║ ████╗ ████║",
  "██╔██╗ ██║ █████╗  ██║   ██║ ██║   ██║ ██║ ██╔████╔██║",
  "██║╚██╗██║ ██╔══╝  ██║   ██║ ╚██╗ ██╔╝ ██║ ██║╚██╔╝██║",
  "██║ ╚████║ ███████╗╚██████╔╝  ╚████╔╝  ██║ ██║ ╚═╝ ██║",
  "╚═╝  ╚═══╝ ╚══════╝ ╚═════╝    ╚═══╝   ╚═╝ ╚═╝     ╚═╝",
}, "\n")

local function pick(source)
  return function() Snacks.picker[source]() end
end

require("snacks").setup({
  picker = {
    enabled = true,
    layout = {
      preset = function() return vim.o.columns >= 120 and "telescope" or "vertical" end,
    },
    sources = {
      files = { exclude = exclude },
      grep = { exclude = exclude },
      projects = { dev = { "~/projects" }, max_depth = 10, patterns = { ".git" } },
    },
  },
  dashboard = {
    enabled = true,
    preset = {
      header = header,
      keys = {
        { icon = " ", key = "e", desc = "New file", action = ":ene | startinsert" },
        { icon = " ", key = "f", desc = "Find file", action = pick("files") },
        { icon = "󱎸 ", key = "g", desc = "Find text", action = pick("grep") },
        { icon = " ", key = "r", desc = "Recent files", action = pick("recent") },
        { icon = " ", key = "p", desc = "Projects", action = pick("projects") },
        { icon = "󰅖 ", key = "q", desc = "Quit", action = ":qa" },
      },
    },
    sections = {
      { section = "header", padding = 3 },
      { section = "keys", gap = 1, padding = 1 },
    },
  },
})

local function toggle_dashboard()
  if vim.bo.filetype ~= "snacks_dashboard" then
    Snacks.dashboard.open({ win = 0 })
    return
  end

  local alt = vim.fn.bufnr("#")
  if alt > 0 and vim.bo[alt].buflisted then vim.cmd.buffer(alt) end
end

vim.keymap.set("n", "<C-p>", pick("files"), { desc = "Find file by name" })
vim.keymap.set("n", "<C-g>", pick("grep"), { desc = "Search text in project" })
vim.keymap.set("n", "<leader>/", pick("lines"), { desc = "Search text in this file" })
vim.keymap.set("n", "<leader>m", toggle_dashboard, { desc = "Toggle menu" })
