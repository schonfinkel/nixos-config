local M = {}

-- Restore the last position in ordinary files, without moving commit-message
-- cursors or reopening a visual selection.
vim.api.nvim_create_autocmd("BufReadPost", {
  group = vim.api.nvim_create_augroup("RestoreLastPosition", { clear = true }),
  callback = function(args)
    local buf = args.buf
    local name = vim.api.nvim_buf_get_name(buf)
    if vim.bo[buf].buftype ~= ""
      or vim.tbl_contains({ "gitcommit", "gitrebase" }, vim.bo[buf].filetype)
      or name:match("[/\\]COMMIT_EDITMSG$")
      or name:match("[/\\]MERGE_MSG$")
      or name:match("[/\\]git%-rebase%-todo$")
      or vim.api.nvim_win_get_cursor(0)[1] > 1 then
      return
    end
    local mark = vim.api.nvim_buf_get_mark(buf, '"')
    if mark[1] > 0 and mark[1] <= vim.api.nvim_buf_line_count(buf) then
      vim.api.nvim_win_set_cursor(0, mark)
    end
  end,
})

return M
