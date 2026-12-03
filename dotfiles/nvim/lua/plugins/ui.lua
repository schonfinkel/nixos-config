local M = {}

function M.setup()
  local map = require("config.keymaps").set

  -- Statusline
  require("lualine").setup({
    options = {
      icons_enabled = true,
      theme = "tokyonight",
      component_separators = { left = "", right = "" },
      section_separators = { left = "", right = "" },
      disabled_filetypes = {},
      always_divide_middle = true,
    },
    sections = {
      lualine_a = { "mode" },
      lualine_b = {
        "branch",
        "diff",
        { "diagnostics", sources = { "nvim_diagnostic" } },
      },
      lualine_c = { "filename" },
      lualine_x = { "encoding", "fileformat", "filetype" },
      lualine_y = { "progress" },
      lualine_z = { "location" },
    },
    inactive_sections = {
      lualine_a = {},
      lualine_b = {},
      lualine_c = { "filename" },
      lualine_x = { "location" },
      lualine_y = {},
      lualine_z = {},
    },
    tabline = {},
    extensions = {},
  })

  -- Colorizer
  require("colorizer").setup({})

  -- Devicons (with a Zsh icon override)
  require("nvim-web-devicons").setup({
    override = {
      zsh = {
        icon = "",
        color = "#428850",
        cterm_color = "65",
        name = "Zsh",
      },
    },
    color_icons = true,
    default = true,
  })

  -- Barbar buffer tabs
  map("n", "<A-,>", "<Cmd>BufferPrevious<CR>", "Previous buffer")
  map("n", "<A-.>", "<Cmd>BufferNext<CR>", "Next buffer")
  map("n", "<A-<>", "<Cmd>BufferMovePrevious<CR>", "Move buffer left")
  map("n", "<A->>", "<Cmd>BufferMoveNext<CR>", "Move buffer right")
  for i = 1, 9 do
    map("n", "<A-" .. i .. ">", "<Cmd>BufferGoto " .. i .. "<CR>", "Goto buffer " .. i)
  end
  map("n", "<A-0>", "<Cmd>BufferLast<CR>", "Goto last buffer")
  map("n", "<A-p>", "<Cmd>BufferPin<CR>", "Pin buffer")
  map("n", "<A-k>", "<Cmd>BufferClose<CR>", "Close buffer")
  map("n", "<C-p>", "<Cmd>BufferPick<CR>", "Pick buffer")
  map("n", "<leader>bb", "<Cmd>BufferOrderByBufferNumber<CR>", "Order buffers by number")
  map("n", "<leader>bd", "<Cmd>BufferOrderByDirectory<CR>", "Order buffers by directory")
  map("n", "<leader>bl", "<Cmd>BufferOrderByLanguage<CR>", "Order buffers by language")
  map("n", "<leader>bw", "<Cmd>BufferOrderByWindowNumber<CR>", "Order buffers by window")
end

return M
