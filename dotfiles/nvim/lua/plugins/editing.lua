local M = {}

function M.setup()
  require("autoclose").setup()
  require("Comment").setup({})
  require("nvim-surround").setup()
end

return M
