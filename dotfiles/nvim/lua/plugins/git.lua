local M = {}

M.dependencies = { "snacks", "telescope" }

function M.setup()
  local map = require("config.keymaps").set

  -- gitsigns: sign column + line blame
  local gitsigns = require("gitsigns")
  gitsigns.setup({
    signs = {
      add = { text = "│" },
      change = { text = "│" },
      delete = { text = "_" },
      topdelete = { text = "‾" },
      changedelete = { text = "~" },
    },
    current_line_blame = true,
    current_line_blame_opts = {
      delay = 300,
    },
    on_attach = function(bufnr)
      local gs = package.loaded.gitsigns
      local function bmap(mode, lhs, rhs, desc)
        vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, desc = desc })
      end

      -- Navigation through hunks
      bmap("n", "]h", function()
        if vim.wo.diff then
          vim.cmd.normal({ "]c", bang = true })
        else
          gs.nav_hunk("next")
        end
      end, "Next git hunk")

      bmap("n", "[h", function()
        if vim.wo.diff then
          vim.cmd.normal({ "[c", bang = true })
        else
          gs.nav_hunk("prev")
        end
      end, "Previous git hunk")

      -- Actions
      bmap("n", "<leader>hs", gs.stage_hunk, "Stage hunk")
      bmap("x", "<leader>hs", function()
        gs.stage_hunk({ vim.fn.line("."), vim.fn.line("v") })
      end, "Stage selected lines")
      bmap("n", "<leader>hr", gs.reset_hunk, "Reset hunk")
      bmap("n", "<leader>hp", gs.preview_hunk, "Preview hunk")
      bmap("n", "<leader>hi", gs.preview_hunk_inline, "Preview hunk inline")
      bmap("n", "<leader>hb", function() gs.blame_line({ full = true }) end, "Blame line (full)")
      bmap("n", "<leader>hB", gs.toggle_current_line_blame, "Toggle line blame")
      bmap("n", "<leader>hw", gs.toggle_word_diff, "Toggle word diff")
      bmap("n", "<leader>hq", gs.setqflist, "Current file hunks to quickfix")
      bmap("n", "<leader>hQ", function() gs.setqflist("all") end, "Repository hunks to quickfix")
      bmap({ "o", "x" }, "ih", gs.select_hunk, "Git hunk text object")
    end,
  })

  -- Neogit: review inline with Tab, stage with s, unstage with u, help with ?.
  require("neogit").setup({
    kind = "tab",
    disable_hint = false,
    commit_editor = {
      kind = "tab",
      show_staged_diff = true,
      spell_check = true,
    },
    integrations = {
      diffview = false,
      codediff = false,
      telescope = true,
    },
  })

  map("n", "<leader>gs", "<cmd>Neogit<cr>", "Open Neogit Status")
  map("n", "<leader>gg", "<cmd>Neogit<cr>", "Open Neogit Status")
  map("n", "<leader>gc", "<cmd>Neogit commit<cr>", "Neogit Commit")

  local builtin = require("telescope.builtin")
  map("n", "<leader>gh", builtin.git_bcommits, "Git history (current file)")
  map("n", "<leader>gH", builtin.git_commits, "Git history (repository)")

  map({ "n", "x" }, "<leader>go", function()
    Snacks.gitbrowse({ what = "permalink" })
  end, "Open code permalink")
  map({ "n", "x" }, "<leader>gy", function()
    Snacks.gitbrowse({
      what = "permalink",
      notify = false,
      open = function(url)
        vim.fn.setreg("+", url)
        vim.notify("Copied code permalink")
      end,
    })
  end, "Copy code permalink")
end

return M
