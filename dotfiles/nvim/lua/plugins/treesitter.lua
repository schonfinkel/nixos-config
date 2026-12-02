local M = {}

function M.setup()
  -- We use an autocmd to start highlighting because the old 'setup' is gone.
  local ts_group = vim.api.nvim_create_augroup("TreesitterSetup", { clear = true })
  vim.api.nvim_create_autocmd("FileType", {
    group = ts_group,
    callback = function(args)
      local bufnr = args.buf
      local ft = vim.bo[bufnr].filetype
      local lang = vim.treesitter.language.get_lang(ft)

      if lang then
        -- pcall prevents startup errors if a specific parser is missing.
        pcall(vim.treesitter.start, bufnr, lang)
      end
    end,
  })

  -- Indentation
  vim.api.nvim_create_autocmd("FileType", {
    group = ts_group,
    callback = function(args)
      local ft = vim.bo[args.buf].filetype
      local has_indent = pcall(require, "nvim-treesitter.indent")

      if has_indent and vim.treesitter.language.get_lang(ft) then
        vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
      end
    end,
  })

  -- Folding logic
  vim.opt.foldmethod = "expr"
  vim.opt.foldexpr = "v:lua.vim.treesitter.foldexpr()"
  vim.opt.foldcolumn = "0"
  vim.opt.foldtext = ""
  -- Start with all folds open
  vim.opt.foldlevel = 99
  vim.opt.foldlevelstart = 99
  vim.opt.foldnestmax = 4
  vim.opt.foldenable = true
end

return M
