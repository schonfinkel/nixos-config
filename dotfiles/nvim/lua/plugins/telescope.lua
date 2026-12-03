local M = {}

function M.setup()
  local map = require("config.keymaps").set
  local actions = require("telescope.actions")
  local builtin = require("telescope.builtin")

  local send_to_quickfix = actions.smart_send_to_qflist + actions.open_qflist
  require("telescope").setup({
    defaults = {
      mappings = {
        i = { ["<C-q>"] = send_to_quickfix },
        n = { ["<C-q>"] = send_to_quickfix },
      },
    },
  })

  map("n", "<leader>ff", builtin.find_files, "Find files")
  map("n", "<leader><leader>", builtin.find_files, "Find files")
  map("n", "<leader>lg", builtin.live_grep, "Search project")
  map("n", "<leader>/", builtin.live_grep, "Search project")
  map("n", "<leader>gf", builtin.git_files, "Git files")
  map("n", "<leader>fb", builtin.buffers, "Find buffers")
  map("n", "<leader>,", builtin.buffers, "Find buffers")
  map("n", "<leader>fh", builtin.help_tags, "Help tags")
  map("n", "<leader>fw", builtin.grep_string, "Search word under cursor")
  map("n", "<leader>fd", builtin.diagnostics, "Find diagnostics")
  map("n", "<leader>fk", builtin.keymaps, "Find keymaps")

  -- Space q is the diagnostic location list; keep quickfix on a separate prefix.
  map("n", "<leader>co", "<cmd>copen<cr>", "Open quickfix")
  map("n", "<leader>cc", "<cmd>cclose<cr>", "Close quickfix")
end

return M
