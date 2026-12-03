local M = {}

-- NOTE: this module is namespaced as `plugins.dap`, so it no longer shadows
-- nvim-dap's own `dap` module (the reason the old flat config had to call this
-- file debugging.lua instead of dap.lua).

function M.setup()
  local map = require("config.keymaps").set
  local dap = require("dap")
  local dapui = require("dapui")

  dapui.setup()

  -- Open/close dap-ui automatically when a debug session starts/ends
  dap.listeners.before.event_initialized["dapui_config"] = function() dapui.open() end
  dap.listeners.before.event_terminated["dapui_config"] = function() dapui.close() end
  dap.listeners.before.event_exited["dapui_config"] = function() dapui.close() end

  -- LLDB debug adapter (shipped by the lldb package as lldb-dap)
  dap.adapters.lldb = {
    type = "executable",
    command = vim.fn.exepath("lldb-dap"),
  }

  -- Odin: build with `odin build . -debug` first. The executable location is
  -- prompted for (defaulting to the project root). A custom program path, args,
  -- or `preRunCommands` loading an odin_lldb.py formatter script belong in the
  -- project's .nvim.lua (enabled by vim.opt.exrc in config/options.lua).
  dap.configurations.odin = {
    {
      type = "lldb",
      request = "launch",
      name = "Odin Debug",
      program = function()
        return vim.fn.input("Path to executable: ", vim.fn.getcwd() .. "/", "file")
      end,
      cwd = "${workspaceFolder}",
      args = {},
      stopOnEntry = false,
    },
  }

  map("n", "<leader>dc", dap.continue, "DAP continue")
  map("n", "<leader>db", dap.toggle_breakpoint, "DAP toggle breakpoint")
  map("n", "<leader>dB", dap.set_breakpoint, "DAP set breakpoint")
  map("n", "<leader>di", dap.step_into, "DAP step into")
  map("n", "<leader>do", dap.step_over, "DAP step over")
  map("n", "<leader>dO", dap.step_out, "DAP step out")
  map("n", "<leader>dt", dap.terminate, "DAP terminate")
  map("n", "<leader>dp", dap.pause, "DAP pause")
  map("n", "<leader>du", dapui.toggle, "DAP UI toggle")
  map({ "n", "v" }, "<leader>de", dapui.eval, "DAP UI eval")
end

return M
