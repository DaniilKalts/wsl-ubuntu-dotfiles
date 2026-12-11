local term_buf

local function term_win()
  if not (term_buf and vim.api.nvim_buf_is_valid(term_buf)) then return end
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    if vim.api.nvim_win_get_buf(win) == term_buf then return win end
  end
end

local function toggle()
  local win = term_win()
  if win then
    if #vim.api.nvim_tabpage_list_wins(0) > 1 then vim.api.nvim_win_hide(win) end
    return
  end

  vim.cmd("botright 12split")
  vim.wo.winfixheight = true
  if term_buf and vim.api.nvim_buf_is_valid(term_buf) then
    vim.api.nvim_set_current_buf(term_buf)
  else
    vim.cmd.terminal()
    local buf = vim.api.nvim_get_current_buf()
    term_buf = buf
    vim.bo[buf].buflisted = false
    vim.api.nvim_create_autocmd("TermClose", {
      buffer = buf,
      once = true,
      callback = function()
        if term_buf == buf then term_buf = nil end
        vim.schedule(function() pcall(vim.api.nvim_buf_delete, buf, { force = true }) end)
      end,
    })
  end
  vim.cmd.startinsert()
end

vim.api.nvim_create_autocmd("TermOpen", {
  group = vim.api.nvim_create_augroup("user_terminal", { clear = true }),
  callback = function()
    vim.wo.number = false
    vim.wo.relativenumber = false
    vim.wo.signcolumn = "no"
    vim.wo.scrolloff = 0
  end,
})

vim.keymap.set({ "n", "t" }, "<C-t>", toggle, { desc = "Toggle terminal" })
vim.keymap.set("n", "<M-=>", "<Cmd>resize +5<CR>", { desc = "Grow window" })
vim.keymap.set("n", "<M-->", "<Cmd>resize -5<CR>", { desc = "Shrink window" })
