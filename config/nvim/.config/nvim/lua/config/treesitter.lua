local max_file_size = 1024 * 1024

local function too_big(buf)
  local stat = vim.uv.fs_stat(vim.api.nvim_buf_get_name(buf))
  return stat ~= nil and stat.size > max_file_size
end

local function start(buf)
  local lang = vim.treesitter.language.get_lang(vim.bo[buf].filetype)
  if lang and vim.treesitter.language.add(lang) and vim.treesitter.query.get(lang, "highlights") then
    vim.treesitter.start(buf, lang)
  end
end

vim.treesitter.language.register("xml", { "xsd", "xslt", "svg" })

vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("user_treesitter", { clear = true }),
  callback = function(args)
    if vim.bo[args.buf].buftype == "" and not too_big(args.buf) then pcall(start, args.buf) end
  end,
})
