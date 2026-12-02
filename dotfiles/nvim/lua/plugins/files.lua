local M = {}

function M.setup()
  local map = require("config.keymaps").set

  require("nvim-tree").setup()

  map("n", "<leader>t", ":NvimTreeToggle<CR>", "Toggle file tree")
  map("n", "<leader>k", ":NvimTreeClose<CR>", "Close file tree")
  map("n", "<leader>f", ":NvimTreeFocus<CR>", "Focus file tree")
end

return M
