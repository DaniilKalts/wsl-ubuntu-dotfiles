local M = {}

local function listed()
  return vim.tbl_filter(function(buf) return vim.bo[buf].buflisted end, vim.api.nvim_list_bufs())
end

local function label(buf, depth)
  local name = vim.api.nvim_buf_get_name(buf)
  if name == "" then return "[No Name]" end
  local parts = vim.split(vim.fn.fnamemodify(name, ":~:."), "/", { plain = true })
  return table.concat(parts, "/", math.max(#parts - depth + 1, 1))
end

function M.tabline()
  local bufs = listed()
  local current = vim.api.nvim_get_current_buf()
  if not vim.bo[current].buflisted then current = vim.fn.bufnr("#") end

  local labels, seen = {}, {}
  for _, buf in ipairs(bufs) do
    labels[buf] = label(buf, 1)
    seen[labels[buf]] = (seen[labels[buf]] or 0) + 1
  end

  local out = {}
  for i, buf in ipairs(bufs) do
    local text = seen[labels[buf]] > 1 and label(buf, 2) or labels[buf]
    local hl = buf == current and "%#TabLineSel#" or "%#TabLine#"
    local modified = vim.bo[buf].modified and " ●" or ""
    table.insert(out, ("%s %d %s%s "):format(hl, i, text:gsub("%%", "%%%%"), modified))
  end

  local tabs = vim.fn.tabpagenr("$")
  local right = tabs > 1 and ("%%=%%#TabLineSel# tab %d/%d "):format(vim.fn.tabpagenr(), tabs) or ""
  return table.concat(out) .. "%#TabLineFill#" .. right
end

local function in_file_window()
  if vim.bo.buftype == "" then return true end
  vim.cmd.wincmd("p")
  return vim.bo.buftype == ""
end

local function go_to(index)
  return function()
    local bufs = listed()
    local buf = bufs[index == -1 and #bufs or index]
    if buf and in_file_window() then vim.api.nvim_set_current_buf(buf) end
  end
end

local function cycle(cmd)
  return function()
    if in_file_window() then vim.cmd(cmd) end
  end
end

local function close_buffer()
  local buf = vim.api.nvim_get_current_buf()
  if vim.bo[buf].buftype ~= "" then
    pcall(vim.cmd.close)
    return
  end

  if vim.bo[buf].modified then
    local choice = vim.fn.confirm(("Save changes to %s?"):format(label(buf, 1)), "&Yes\n&No\n&Cancel", 1)
    if choice == 1 then
      if not pcall(vim.cmd.write) then return end
    elseif choice ~= 2 then
      return
    end
  end

  local others = vim.tbl_filter(function(b) return b ~= buf end, listed())
  for _, win in ipairs(vim.fn.win_findbuf(buf)) do
    vim.api.nvim_win_call(win, function()
      local alt = vim.fn.bufnr("#")
      if alt > 0 and alt ~= buf and vim.bo[alt].buflisted then
        vim.api.nvim_set_current_buf(alt)
      elseif #others > 0 then
        vim.cmd.bprevious()
      else
        vim.cmd.enew()
      end
    end)
  end

  if vim.api.nvim_buf_is_valid(buf) then pcall(vim.api.nvim_buf_delete, buf, { force = true }) end
end

vim.o.tabline = "%!v:lua.require'config.buffers'.tabline()"

local map = vim.keymap.set
map("n", "<Tab>", cycle("bnext"), { desc = "Next buffer" })
map("n", "<S-Tab>", cycle("bprevious"), { desc = "Previous buffer" })
map("n", "<C-i>", "<C-i>", { desc = "Jump forward" })
map("n", "<leader>w", close_buffer, { desc = "Close buffer" })
map("n", "<leader>0", go_to(-1), { desc = "Go to last buffer" })
for i = 1, 9 do
  map("n", "<leader>" .. i, go_to(i), { desc = "Go to buffer " .. i })
end

return M
