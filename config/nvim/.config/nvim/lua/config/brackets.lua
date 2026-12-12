local mini_pairs = require("mini.pairs")

mini_pairs.setup()

vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("user_xml_brackets", { clear = true }),
  pattern = { "xml", "xsd", "xslt", "svg" },
  callback = function(args)
    mini_pairs.map_buf(args.buf, "i", "<", { action = "open", pair = "<>", register = { cr = false } })
    mini_pairs.map_buf(args.buf, "i", ">", { action = "close", pair = "<>" })
  end,
})
