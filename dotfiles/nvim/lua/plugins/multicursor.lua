local M = {}

function M.setup()
  local mc = require("multicursor-nvim")
  mc.setup()

  local map = require("config.keymaps").set
  local modes = { "n", "x" }

  map(modes, "<C-n>", function() mc.matchAddCursor(1) end, "Multicursor: next match")
  map(modes, "<leader>mn", function() mc.matchAddCursor(1) end, "Multicursor: next match")
  map(modes, "<leader>mN", function() mc.matchAddCursor(-1) end, "Multicursor: previous match")
  map(modes, "<leader>ms", function() mc.matchSkipCursor(1) end, "Multicursor: skip match")
  map(modes, "<leader>ma", mc.matchAllAddCursors, "Multicursor: all matches")
  map(modes, "<leader>mj", function() mc.lineAddCursor(1) end, "Multicursor: add below")
  map(modes, "<leader>mk", function() mc.lineAddCursor(-1) end, "Multicursor: add above")
  map(modes, "<leader>mt", mc.toggleCursor, "Multicursor: toggle cursors")
  map("n", "<leader>mv", mc.restoreCursors, "Multicursor: restore cursors")

  -- Temporary mappings are removed when the multicursor session ends.
  mc.addKeymapLayer(function(layerMap)
    layerMap(modes, "<leader>mx", mc.deleteCursor, { desc = "Multicursor: delete cursor" })
    layerMap(modes, "<leader>m[", mc.prevCursor, { desc = "Multicursor: previous cursor" })
    layerMap(modes, "<leader>m]", mc.nextCursor, { desc = "Multicursor: next cursor" })
    layerMap("n", "<Esc>", function()
      mc.clearCursors()
      vim.cmd.nohlsearch()
      vim.cmd.echo('""')
    end, { desc = "Clear cursors and search highlighting" })
  end)

  local function highlights()
    local hl = vim.api.nvim_set_hl
    hl(0, "MultiCursorCursor", { reverse = true })
    hl(0, "MultiCursorVisual", { link = "Visual" })
    hl(0, "MultiCursorSign", { link = "SignColumn" })
    hl(0, "MultiCursorMatchPreview", { link = "Search" })
    hl(0, "MultiCursorDisabledCursor", { link = "CursorLine" })
    hl(0, "MultiCursorDisabledVisual", { link = "Visual" })
    hl(0, "MultiCursorDisabledSign", { link = "SignColumn" })
  end

  vim.api.nvim_create_autocmd("ColorScheme", {
    group = vim.api.nvim_create_augroup("MulticursorHighlights", { clear = true }),
    callback = highlights,
  })
  highlights()
end

return M
