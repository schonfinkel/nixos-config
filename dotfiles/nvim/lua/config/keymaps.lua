local M = {}

-- The leader must be set before any <leader> mapping is defined.
vim.g.mapleader = " "

--- Wrapper around vim.keymap.set with sane defaults: silent on, and a
--- description. Pass a string for `desc_or_opts`, or an opts table to override
--- (e.g. { buffer = bufnr, desc = "..." }).
function M.set(mode, lhs, rhs, desc_or_opts)
  local opts = type(desc_or_opts) == "string" and { desc = desc_or_opts } or (desc_or_opts or {})
  if opts.silent == nil then
    opts.silent = true
  end
  vim.keymap.set(mode, lhs, rhs, opts)
end

-- Neutralize the default leader key press so " " only ever acts as a prefix.
M.set("n", " ", "<Nop>", { remap = false })

-- Move selected lines
M.set("v", "K", ":m '<-2<CR>gv=gv", "Move line up")
M.set("v", "J", ":m '>+1<CR>gv=gv", "Move line down")

-- Buffer-wide word substitution (live preview via inccommand).
M.set("n", "<leader>s", [[:%s/\<<C-r><C-w>\>/<C-r><C-w>/gI<Left><Left><Left>]], "Search and replace word")

-- Clear search highlight with Escape.
M.set("n", "<ESC>", ":nohlsearch<Bar>:echo<CR>", "Clear search highlight")

return M
