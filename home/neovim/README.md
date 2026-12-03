# Neovim workflow

Plugins are installed by Home Manager from the flake's pinned nixpkgs. The
leader key is **Space**. `Space fk` searches the active mappings.

## Layout

- `packages.nix` is the install manifest: the Nix-side plugin categories.
- `dotfiles/nvim/lua/config/` is foundational config, loaded first in a fixed
  order (`options` → `keymaps` → `autocmds`). `keymaps.lua` also exports a
  `set(mode, lhs, rhs, desc_or_opts)` helper used everywhere.
- `dotfiles/nvim/lua/plugins/` holds one module per concern. `plugins/init.lua`
  **auto-discovers** every `*.lua` there and loads them in dependency order:
  each module optionally declares `M.dependencies = { ... }` (local module
  names) and a `M.setup()`; the loader requires all specs (side-effect free),
  topologically sorts them, then runs `setup()` in that order.

To add a plugin: add the package in `packages.nix`, then (only if it needs
setup/mappings) drop a `lua/plugins/<name>.lua` module. Installed-but-unconfigured
plugins (e.g. Octo) need no Lua file — they're still loaded by Neovim. Rebuild
the host to deploy changes.

## Writing a plugin module

Every module has the same shape:

```lua
local M = {}

-- Optional: sibling plugin modules whose setup() must run first.
M.dependencies = { "snacks", "telescope" }

function M.setup()
  -- require the plugin, call setup(), register keymaps, ...
end

return M
```

When a module needs another module's configuration to already be in place, there
are a few idiomatic ways to express it:

1. **Sibling dependency (preferred)** — list the module in `M.dependencies`.
   The loader topologically sorts all modules and runs `setup()` in dependency
   order, with cycle detection. Write the dependency as `"snacks"` or
   `"plugins.snacks"` (both are accepted); an unknown name triggers a warning.
2. **External / raw plugin** — if the dependency is a package in `packages.nix`
   with no `lua/plugins/*.lua` module (configured by its own `plugin/` autoload,
   e.g. vim-sleuth), it is already loaded before any of our modules. Just
   `require(...)`/use it inside `M.setup()`; no ordering needed.
3. **Defer to an event** — if the dependency is only needed in a certain context,
   do the work inside `M.setup()` under an autocmd (`BufEnter`, `VeryLazy`,
   `User` …) rather than at startup.
4. **Shared logic** — for logic used by several modules, extract it into a plain
   module under `lua/config/` and `require` it from each; it is not a plugin and
   carries no setup ordering of its own.

## Multicursor

The new `multicursor.nvim` replaces `vim-visual-multi`.

| Keys (normal or visual mode) | Action |
| --- | --- |
| `Ctrl-n` / `Space mn` | Add next matching word/selection |
| `Space mN` | Add previous match |
| `Space ms` | Skip next match |
| `Space ma` | Add all matches in this buffer |
| `Space mj` / `Space mk` | Add cursor below/above |
| `Space mt` | Toggle extra cursors; move the main cursor independently |
| `Space mx` | Delete the main cursor during a multicursor session |
| `Space m[` / `Space m]` | Choose previous/next cursor during a session |
| `Space mv` (normal mode) | Restore the previous cursor set |
| `Esc` (normal mode) | Clear cursors and search highlighting |

Put the cursor on a word, use `Ctrl-n` to select the occurrences you want,
then `c`, type the replacement, and press `Esc` to leave insert mode. Press
`Esc` again to clear the cursors. Ordinary motions, insertions, and deletions
work across enabled cursors. Insert-mode completion retains its own mappings.
See `:help multicursor` for more.

Use `Space r` for semantic LSP rename across references. Use `Space s` for
buffer-wide substitution, now with live split previews. For sequential search
edits, search with `/pattern`, use `cgn`, type the replacement, then repeat with
`.`; use `n` to skip a match.

## Git while editing: Gitsigns

| Keys | Action |
| --- | --- |
| `]h` / `[h` | Next/previous hunk (native diff navigation in diff windows) |
| `Space hs` | Stage/unstage the hunk under the cursor |
| Visual selection, `Space hs` | Stage only selected changed lines |
| `Space hr` | Reset the current hunk, discarding its unstaged changes |
| `Space hp` / `Space hi` | Floating / inline hunk preview |
| `Space hb` | Full blame information for current line |
| `Space hB` | Toggle automatic line blame |
| `Space hw` | Toggle word-level diff highlights |
| `Space hq` / `Space hQ` | Current file / repository hunks in quickfix |
| `ih` in visual or operator-pending mode | Hunk text object (`vih`, `yih`) |

For a focused commit: select related changed lines with `V`, stage them with
`Space hs`, then open Neogit to review the staged changes.

## Git overview: Neogit

`Space gg` or `Space gs` opens status in a tab. Neogit uses its built-in inline
diffs; Diffview is no longer installed.

| Keys inside Neogit | Action |
| --- | --- |
| `Tab` | Expand/collapse a file or hunk |
| `s` / `u` | Stage / unstage file, hunk, or selected diff lines |
| `c`, then `c` | Create a commit |
| `Ctrl-c Ctrl-c` in the commit editor | Submit commit message |
| `Ctrl-c Ctrl-k` in the commit editor | Abort |
| `P` / `p` | Push / pull menu |
| `b` / `l` / `r` | Branch / log / rebase menu |
| `?` | Available actions and keys |
| `q` | Close the current view |

The commit editor shows the staged diff and enables spell checking.
`Space gc` opens the commit menu directly.

### History and sharing

- `Space gh`: Telescope history for the current file.
- `Space gH`: Telescope repository history.
- `Space go`: open a code permalink in the browser.
- `Space gy`: copy a code permalink to the system clipboard.
- The permalink mappings also accept visual line selections and use Snacks.
  Links show committed content, not unsaved or uncommitted edits; line numbers
  can differ after local edits. With multiple remotes, choose the intended one.

Octo is installed for future GitHub review workflows, but has **no setup call
or custom mappings** yet. GitHub CLI is managed by the programming module.

## Finding and working through results

Existing Telescope shortcuts remain available, with these additions:

| Keys | Action |
| --- | --- |
| `Space Space` | Find files (alias for `Space ff`) |
| `Space ,` | Find buffers (alias for `Space fb`) |
| `Space /` | Search project (alias for `Space lg`) |
| `Space fw` | Search word under cursor |
| `Space fd` | Find diagnostics |
| `Space fk` | Find keymaps |
| `Ctrl-q` inside Telescope | Send selected results, or all results if none selected, to quickfix |
| `Space co` / `Space cc` | Open / close quickfix |
| `]q` / `[q` | Next / previous quickfix entry (Neovim built-ins) |

Use `Tab` in Telescope to select particular results before sending them to
quickfix. The result list remains available while you edit and switch files.
`Space q` still opens the current buffer's diagnostic location list.

## Editing conveniences

- Splits open below or to the right.
- Ordinary files reopen at their last cursor position; Git message/rebase
  buffers are excluded.
- `vim-sleuth` detects indentation, including project EditorConfig declarations;
  four spaces remain the fallback. `:verbose setlocal shiftwidth? expandtab?`
  shows the effective values. Treesitter still supplies indentation rules.
- Surround existing text with `ysiw"`, change quotes with `cs"'`, or remove
  quotes with `ds"`. In visual mode, `S` adds a surround. See `:help nvim-surround`.

Oil, Undotree, and Treesitter text objects have not been added.

## Sources

- [multicursor usage](https://github.com/jake-stewart/multicursor.nvim)
- [Neogit usage and mappings](https://github.com/NeogitOrg/neogit)
- [Gitsigns actions and quickfix](https://github.com/lewis6991/gitsigns.nvim)
- [Snacks gitbrowse](https://github.com/folke/snacks.nvim/blob/main/docs/gitbrowse.md)
- [Minimal setup ideas](https://www.khuedoan.com/posts/minimal-neovim-setup-from-scratch)
- [Editing and quickfix workflow ideas](https://seniormars.com/posts/neovim-workflow/)
