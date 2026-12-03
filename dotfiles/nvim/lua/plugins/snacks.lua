local M = {}

function M.setup()
  -- Required by opencode.nvim for its prompt UI (input + picker).
  require("snacks").setup({
    input = { enabled = true },
    picker = { enabled = true },
  })
end

return M
