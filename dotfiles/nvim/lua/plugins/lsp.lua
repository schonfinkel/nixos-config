local M = {}

function M.setup()
  local map = require("config.keymaps").set

  map("n", "<leader>r", vim.lsp.buf.rename, "Rename symbol")

  local capabilities = require("blink.cmp").get_lsp_capabilities()

  map("n", "<space>e", vim.diagnostic.open_float, "Diagnostic float")
  map("n", "<space>q", vim.diagnostic.setloclist, "Diagnostic location list")

  -- Map the following keys only after a language server attaches to a buffer.
  local on_attach = function(client, bufnr)
    -- F#/FsAutoComplete: on a project that hasn't fully loaded/typechecked,
    -- FSAC answers semanticTokens and inlayHint requests with -32603 "No check
    -- results found", and Neovim's main thread spins synchronously at ~100% CPU
    -- (RPC-dead, UI hangs) processing them. Strip both providers for ionide so
    -- they're never requested.
    if client.name == "ionide" then
      client.server_capabilities.semanticTokensProvider = nil
      client.server_capabilities.inlayHintProvider = nil
    end

    if client.server_capabilities.inlayHintProvider then
      vim.lsp.inlay_hint.enable()
    end

    vim.api.nvim_set_option_value("omnifunc", "v:lua.vim.lsp.omnifunc", { buf = bufnr })

    -- NOTE: hover is normal-mode only so visual `K` (move line up) is not shadowed.
    map("n", "K", vim.lsp.buf.hover, { buffer = bufnr, desc = "Hover" })
    map({ "n", "v" }, "gd", vim.lsp.buf.definition, { buffer = bufnr, desc = "Go to definition" })
    map({ "n", "v" }, "gD", vim.lsp.buf.declaration, { buffer = bufnr, desc = "Go to declaration" })
    map({ "n", "v" }, "gy", vim.lsp.buf.type_definition, { buffer = bufnr, desc = "Go to type definition" })
    map({ "n", "v" }, "gI", vim.lsp.buf.implementation, { buffer = bufnr, desc = "Go to implementation" })
    map("n", "gs", vim.lsp.buf.signature_help, { buffer = bufnr, desc = "Signature help" })
    map("n", "gr", vim.lsp.buf.references, { buffer = bufnr, desc = "References" })
    map("n", "<leader>ca", vim.lsp.buf.code_action, { buffer = bufnr, desc = "Code action" })

    map("n", "<space>cf", function()
      require("conform").format({ async = true, lsp_fallback = true })
    end, { buffer = bufnr, desc = "Format buffer" })

    map("n", "<space>gp", vim.diagnostic.goto_prev, { buffer = bufnr, desc = "Previous diagnostic" })
    map("n", "<space>gn", vim.diagnostic.goto_next, { buffer = bufnr, desc = "Next diagnostic" })

    map("n", "<space>wa", vim.lsp.buf.add_workspace_folder, { buffer = bufnr, desc = "Add workspace folder" })
    map("n", "<space>wr", vim.lsp.buf.remove_workspace_folder, { buffer = bufnr, desc = "Remove workspace folder" })
    map("n", "<space>wl", vim.lsp.buf.list_workspace_folders, { buffer = bufnr, desc = "List workspace folders" })
  end

  -- Code formatters
  local erlfmt = {
    meta = {
      url = "https://github.com/WhatsApp/erlfmt",
      description = "An opinionated Erlang code formatter.",
    },
    command = "erlfmt",
    args = { "-" },
    stdin = true,
  }
  require("conform").setup({
    formatters_by_ft = {
      erlang = { "erlfmt" },
      elixir = { "elixir-ls" },
      gleam = { "gleam" },
      ocaml = { "ocamlformat" },
      odin = { "odinfmt" },
      rust = { "rustfmt" },
      zig = { "zigfmt" },
    },
    formatters = {
      erlfmt = erlfmt,
    },
  })

  vim.api.nvim_create_autocmd("BufWritePre", {
    pattern = "*",
    callback = function(args)
      require("conform").format({ bufnr = args.buf })
    end,
  })

  -- Bash
  vim.lsp.config["bashls"] = {
    on_attach = on_attach,
    capabilities = capabilities,
    filetypes = { "sh" },
    root_markers = { ".git" },
  }
  vim.lsp.enable("bashls")

  -- Elixir
  vim.lsp.config["elixirls"] = {
    on_attach = on_attach,
    capabilities = capabilities,
    cmd = { "elixir-ls" },
    filetypes = { "elixir", "eelixir", "heex", "surface" },
    root_markers = { "mix.exs", ".git" },
  }
  vim.lsp.enable("elixirls")

  -- Erlang
  vim.lsp.config["elp"] = {
    on_attach = on_attach,
    capabilities = capabilities,
    filetypes = { "erlang" },
    root_markers = { "rebar.config", "erlang.mk", ".git" },
    settings = {
      elp = {
        diagnostics = {
          disabled = { "W0030", "W0031", "W0032" },
        },
      },
    },
  }
  vim.lsp.enable("elp")

  -- F#
  -- Ionide-vim ships ftdetect/syntax/indent for *.fs,*.fsi,*.fsx and an
  -- lsp/ionide.lua base config (returns ionide.config.make_config()). It also
  -- auto-enables the LSP on load via lsp_auto_setup. make_config() reads the
  -- g:fsharp#* globals below at startup, so set them before the client starts.
  vim.g["fsharp#backend"] = "nvim"
  vim.g["fsharp#fsi_window_command"] = "vnew"
  vim.g["fsharp#automatic_workspace_init"] = 1
  -- Disable CodeLens. Its CursorHold/InsertLeave auto-refresh autocmd drives
  -- FsAutoComplete into a CodeLensResolve error-loop on projects that don't
  -- fully typecheck, flooding lsp.log (GBs) until Neovim hangs/OOMs.
  vim.g["fsharp#lsp_codelens"] = 0

  -- Merge our keymaps (on_attach), blink completion capabilities and inlay
  -- hints over Ionide's base config. require('ionide').setup{} is deprecated in
  -- favour of vim.lsp.config()/vim.lsp.enable(); this override is merged with
  -- lsp/ionide.lua, so Ionide's cmd/root_dir/handlers/on_init (FSI init) stay.
  vim.lsp.config["ionide"] = {
    on_attach = on_attach,
    capabilities = capabilities,
    settings = {
      FSharp = {
        enableReferenceCodeLens = false,
        enableMSBuildProjectGraph = true,
        inlayHints = {
          enabled = false,
          typeAnnotations = true,
          parameterNames = true,
        },
      },
    },
  }
  vim.lsp.enable("ionide")

  -- Gleam
  vim.lsp.config["gleam"] = {
    on_attach = on_attach,
    capabilities = capabilities,
    cmd = { "gleam", "lsp" },
    filetypes = { "gleam" },
    root_markers = { "gleam.toml" },
  }
  vim.lsp.enable("gleam")

  -- Lua
  vim.lsp.config["lua_ls"] = {
    on_attach = on_attach,
    capabilities = capabilities,
    filetypes = { "lua" },
    root_markers = { ".luarc.json", ".luarc.jsonc", ".git" },
    settings = {
      Lua = {
        runtime = {
          version = "LuaJIT",
        },
        diagnostics = {
          globals = { "vim" },
        },
        workspace = {
          library = vim.api.nvim_get_runtime_file("", true),
        },
        telemetry = {
          enable = false,
        },
      },
    },
  }
  vim.lsp.enable("lua_ls")

  -- Nix
  vim.lsp.enable("nixd")

  -- Python
  vim.lsp.config("pyrefly", {
    on_attach = on_attach,
    capabilities = capabilities,
    cmd = { "uv", "run", "pyrefly", "lsp" },
    filetypes = { "python" },
    root_markers = { "pyproject.toml", "setup.py", ".git" },
  })
  vim.lsp.enable("pyrefly")

  -- Ocaml
  vim.lsp.config["ocamlsp"] = {
    on_attach = on_attach,
    capabilities = capabilities,
    cmd = { "ocamllsp", "--fallback-read-dot-merlin" },
    root_markers = { "dune-project", "dune-workspace", ".git" },
    filetypes = { "ocaml", "ocaml.interface", "dune" },
  }
  vim.lsp.enable("ocamlsp")

  -- Odin
  vim.lsp.config["ols"] = {
    on_attach = on_attach,
    capabilities = capabilities,
    cmd = { "ols" },
    filetypes = { "odin" },
    root_markers = { "ols.json", ".git" },
  }
  vim.lsp.enable("ols")

  -- Terraform
  vim.lsp.config["terraformls"] = {
    on_attach = on_attach,
    capabilities = capabilities,
    filetypes = { "terraform" },
    root_markers = { ".terraform", ".git" },
  }
  vim.lsp.enable("terraformls")

  vim.g.terraform_fmt_on_save = 1
  vim.g.terraform_align = 1
end

return M
