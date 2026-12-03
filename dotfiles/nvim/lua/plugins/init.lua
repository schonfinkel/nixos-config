local M = {}

--- Discover plugin modules under lua/plugins/ (excluding this loader).
--- @return string[] module names, sorted
local function discover()
  local dir = vim.fs.joinpath(vim.fn.stdpath("config"), "lua", "plugins")
  local names = {}
  for name, kind in vim.fs.dir(dir) do
    -- Home Manager symlinks each file, so entries are "link" rather than "file".
    if (kind == "file" or kind == "link") and name:sub(-4) == ".lua" and name ~= "init.lua" then
      names[#names + 1] = name:sub(1, -5)
    end
  end
  table.sort(names)
  return names
end

--- Load every plugin in dependency order:
--- 1. require each module (side-effect free: it only returns a spec);
--- 2. topologically sort the specs by their declared `dependencies`;
--- 3. run each spec's `setup` in that order.
---
--- Each plugin module has the shape:
---   local M = {}
---   M.dependencies = { "snacks", "telescope" }  -- optional, local module names
---   function M.setup() ... end
---   return M
local function load_ordered()
  local names = discover()
  local specs = {}
  for _, name in ipairs(names) do
    specs[name] = require("plugins." .. name) or {}
  end

  -- Accept a dependency as either its bare module name ("snacks") or its full
  -- path ("plugins.snacks"), so a module can be copied verbatim between styles.
  local function normalize(dep)
    return dep:gsub("^plugins%.", "")
  end

  local done, order = {}, {}
  local visiting = {}
  local function visit(name)
    if done[name] then
      return
    end
    assert(not visiting[name], "plugin dependency cycle involving plugins." .. name)
    visiting[name] = true
    for _, dep in ipairs(specs[name].dependencies or {}) do
      local dep_name = normalize(dep)
      if specs[dep_name] then
        visit(dep_name)
      else
        vim.notify(
          ("plugins.%s depends on unknown module '%s'"):format(name, dep),
          vim.log.levels.WARN
        )
      end
    end
    visiting[name] = false
    done[name] = true
    order[#order + 1] = name
  end
  for _, name in ipairs(names) do
    visit(name)
  end

  for _, name in ipairs(order) do
    if specs[name].setup then
      specs[name].setup()
    end
  end
end

load_ordered()

return M
