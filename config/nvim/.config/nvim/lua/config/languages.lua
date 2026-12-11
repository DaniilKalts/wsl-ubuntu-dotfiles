local highlighted = {
  "go",
  "gomod",
  "gosum",
  "gowork",
  "gotmpl",
  "sql",
  "yaml",
  "xml",
  "xsd",
  "xslt",
  "svg",
  "json",
  "toml",
  "proto",
  "dockerfile",
  "make",
  "sh",
  "bash",
}

vim.treesitter.language.register("xml", { "xsd", "xslt", "svg" })

vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("user_treesitter", { clear = true }),
  pattern = highlighted,
  callback = function(args)
    if vim.bo[args.buf].buftype == "" then pcall(vim.treesitter.start, args.buf) end
  end,
})

local servers = {
  gopls = {
    cmd = { "gopls" },
    filetypes = { "go", "gomod", "gowork", "gotmpl" },
    root_markers = { "go.work", "go.mod", ".git" },
    settings = {
      gopls = {
        staticcheck = true,
        hints = {
          compositeLiteralFields = true,
          constantValues = true,
          functionTypeParameters = true,
          parameterNames = true,
        },
      },
    },
  },
  yamlls = {
    cmd = { "yaml-language-server", "--stdio" },
    filetypes = { "yaml" },
    root_markers = { ".git" },
    settings = {
      redhat = { telemetry = { enabled = false } },
      yaml = { keyOrdering = false, format = { enable = true }, schemaStore = { enable = true } },
    },
  },
  sqls = {
    cmd = { "sqls" },
    filetypes = { "sql" },
    root_markers = { "config.yml", ".git" },
    handlers = {
      ["window/showMessage"] = function(err, result, ctx)
        if not (result and result.message:find("no database connection", 1, true)) then
          return vim.lsp.handlers["window/showMessage"](err, result, ctx)
        end
      end,
    },
  },
  lemminx = {
    cmd = { "lemminx" },
    filetypes = { "xml", "xsd", "xslt", "svg" },
    root_markers = { ".git" },
  },
}

for name, config in pairs(servers) do
  vim.lsp.config(name, config)
  if vim.fn.executable(config.cmd[1]) == 1 then vim.lsp.enable(name) end
end

vim.lsp.inlay_hint.enable(true)

local function organize_go_imports(buf, client)
  local params = vim.lsp.util.make_range_params(0, client.offset_encoding)
  params.context = { only = { "source.organizeImports" }, diagnostics = {} }
  local response = client:request_sync("textDocument/codeAction", params, 3000, buf)
  for _, action in ipairs(response and response.result or {}) do
    if action.edit then vim.lsp.util.apply_workspace_edit(action.edit, client.offset_encoding) end
  end
end

vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("user_lsp_attach", { clear = true }),
  callback = function(args)
    local buf = args.buf
    local client = assert(vim.lsp.get_client_by_id(args.data.client_id))
    client.server_capabilities.semanticTokensProvider = nil

    if client:supports_method("textDocument/completion") then
      vim.lsp.completion.enable(true, client.id, buf, { autotrigger = true })
    end

    if client.name == "gopls" then
      vim.api.nvim_create_autocmd("BufWritePre", {
        group = vim.api.nvim_create_augroup("user_go_format_" .. buf, { clear = true }),
        buffer = buf,
        callback = function()
          organize_go_imports(buf, client)
          vim.lsp.buf.format({ bufnr = buf, id = client.id, timeout_ms = 3000 })
        end,
      })
    end

    local function map(lhs, rhs, desc) vim.keymap.set("n", lhs, rhs, { buffer = buf, desc = desc }) end
    map("gd", vim.lsp.buf.definition, "Go to definition")
    map("gD", vim.lsp.buf.declaration, "Go to declaration")
    map("<leader>d", vim.lsp.buf.definition, "Go to definition")
    map("<leader>D", vim.lsp.buf.type_definition, "Go to type definition")
    map("<leader>I", vim.lsp.buf.implementation, "Go to implementations")
    map("<leader>R", vim.lsp.buf.references, "References")
    map("<leader>r", vim.lsp.buf.rename, "Rename symbol")
    map("<leader>i", vim.lsp.buf.hover, "Hover documentation")
  end,
})

local function pum(when_open, otherwise)
  return function() return vim.fn.pumvisible() == 1 and when_open or otherwise end
end

vim.keymap.set("i", "<C-j>", pum("<C-n>", "<C-j>"), { expr = true, desc = "Next completion" })
vim.keymap.set("i", "<C-k>", pum("<C-p>", "<C-k>"), { expr = true, desc = "Previous completion" })
vim.keymap.set("i", "<CR>", function()
  return vim.fn.pumvisible() == 1 and vim.fn.complete_info({ "selected" }).selected ~= -1 and "<C-y>" or "<CR>"
end, { expr = true, desc = "Accept completion" })
vim.keymap.set("i", "<C-Space>", vim.lsp.completion.get, { desc = "Show completion" })
