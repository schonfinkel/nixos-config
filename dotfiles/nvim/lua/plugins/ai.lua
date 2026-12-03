local M = {}

-- opencode.nvim's prompt UI is built on Snacks (input + picker).
M.dependencies = { "snacks" }

function M.setup()
  local map = require("config.keymaps").set

  ---@type opencode.Opts
  vim.g.opencode_opts = {}
  local opencode = require("opencode")

  map("n", "<leader>oa", function() opencode.ask() end, "Opencode: ask")
  map("n", "<leader>oA", function() opencode.ask("@cursor: ") end, "Opencode: ask about this")
  map("v", "<leader>oa", function() opencode.ask("@selection: ") end, "Opencode: ask about selection")
  map("n", "<leader>ot", function() opencode.toggle() end, "Opencode: toggle embedded")
  map("n", "<leader>on", function() opencode.command("session_new") end, "Opencode: new session")
  map("n", "<leader>oy", function() opencode.command("messages_copy") end, "Opencode: copy last message")
  map("n", "<leader>op", function() opencode.select_prompt() end, "Opencode: select prompt")
  map({ "n", "v" }, "<leader>oe", function() opencode.prompt("Explain @cursor and its context") end, "Opencode: explain code")
end

return M
