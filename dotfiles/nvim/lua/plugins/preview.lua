local M = {}

M.dependencies = { "telescope" }

function M.setup()
  local map = require("config.keymaps").set

  require("livepreview.config").set({
    port = 5500,
    browser = "default",
    dynamic_root = false,
    sync_scroll = true,
    picker = "telescope",
    address = "127.0.0.1",
  })

  map("n", "<leader>p", ":LivePreview start<CR>", "Start live preview")
  map("n", "<leader>P", ":LivePreview close<CR>", "Close live preview")
  map("n", "<leader>pp", ":LivePreview pick<CR>", "Pick live preview")
end

return M
