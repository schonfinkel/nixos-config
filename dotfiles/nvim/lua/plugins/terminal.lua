local M = {}

M.dependencies = { "snacks" }

function M.setup()
  local map = require("config.keymaps").set

  local function toggle_term()
    Snacks.terminal.toggle(nil, {
      win = {
        position = "float",
        border = "rounded",
        width = 0.8,
        height = 0.8,
      },
    })
  end

  map("n", [[<C-\>]], toggle_term, "Toggle floating terminal")
  map("t", [[<C-\>]], toggle_term, "Toggle floating terminal")
end

return M
