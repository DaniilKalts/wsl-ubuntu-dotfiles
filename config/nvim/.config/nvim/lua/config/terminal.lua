local map = vim.keymap.set

local terms = {}
local last = 1

local function is_vertical(id) return id > 3 end

local function window_of(buf)
  if not (buf and vim.api.nvim_buf_is_valid(buf)) then return end
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    if vim.api.nvim_win_get_buf(win) == buf then return win end
  end
end

local function open_window(id)
  local vertical = is_vertical(id)
  for other, buf in pairs(terms) do
    local win = is_vertical(other) == vertical and window_of(buf)
    if win then
      vim.api.nvim_set_current_win(win)
      vim.cmd(vertical and "belowright split" or "belowright vsplit")
      return
    end
  end

  if vertical then
    vim.cmd(("botright %dvsplit"):format(math.floor(vim.o.columns * 0.4)))
    vim.wo.winfixwidth = true
  else
    vim.cmd("botright 12split")
    vim.wo.winfixheight = true
  end
end

local function create(id)
  vim.cmd.terminal()
  local buf = vim.api.nvim_get_current_buf()
  terms[id] = buf
  vim.b[buf].term_id = id
  vim.bo[buf].buflisted = false
  vim.api.nvim_create_autocmd("TermClose", {
    buffer = buf,
    once = true,
    callback = function()
      if terms[id] == buf then terms[id] = nil end
      vim.schedule(function() pcall(vim.api.nvim_buf_delete, buf, { force = true }) end)
    end,
  })
end

local function toggle(id)
  last = id
  local win = window_of(terms[id])
  if win then
    if #vim.api.nvim_tabpage_list_wins(0) > 1 then vim.api.nvim_win_hide(win) end
    return
  end

  open_window(id)
  if terms[id] and vim.api.nvim_buf_is_valid(terms[id]) then
    vim.api.nvim_set_current_buf(terms[id])
  else
    create(id)
  end
  vim.cmd.startinsert()
end

vim.api.nvim_create_autocmd("TermOpen", {
  group = vim.api.nvim_create_augroup("user_terminal", { clear = true }),
  callback = function()
    vim.wo.number = false
    vim.wo.relativenumber = false
    vim.wo.scrolloff = 0
  end,
})

map({ "n", "t" }, "<C-t>", function() toggle(vim.b.term_id or last) end, { desc = "Toggle terminal" })
for id = 1, 6 do
  map({ "n", "t" }, "<M-" .. id .. ">", function() toggle(id) end, { desc = "Toggle terminal " .. id })
end
