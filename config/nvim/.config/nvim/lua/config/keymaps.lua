local map = vim.keymap.set

map("i", "jk", "<Esc>", { desc = "Exit insert mode" })
map("n", "<Esc>", "<Cmd>nohlsearch<CR>", { desc = "Clear search highlight" })
map("n", "<leader>h", "<Cmd>nohlsearch<CR>", { desc = "Clear search highlight" })

map("x", "<", "<gv", { desc = "Indent left" })
map("x", ">", ">gv", { desc = "Indent right" })

for key, arrow in pairs({ h = "Left", j = "Down", k = "Up", l = "Right" }) do
  local desc = "Go to " .. arrow:lower() .. " window"
  map("n", "<C-" .. key .. ">", "<C-w>" .. key, { desc = desc })
  map("n", "<" .. arrow .. ">", "<C-w>" .. key, { desc = desc })
  map("t", "<C-" .. key .. ">", [[<C-\><C-n><C-w>]] .. key, { desc = desc })
end

map("n", "<leader>=", "<Cmd>vertical resize +5<CR>", { desc = "Wider window" })
map("n", "<leader>-", "<Cmd>vertical resize -5<CR>", { desc = "Narrower window" })

map("n", "gco", "o<Esc>Vcx<Esc><Cmd>normal gcc<CR>fxa<BS>", { desc = "Add comment below" })
map("n", "gcO", "O<Esc>Vcx<Esc><Cmd>normal gcc<CR>fxa<BS>", { desc = "Add comment above" })
