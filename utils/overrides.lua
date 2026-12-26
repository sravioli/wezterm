---@module "utils.overrides"
---@author sravioli
---@license GNU-GPLv2

-- Loads every `overrides/*.lua` once, in byte order of name, before any plugin
-- loads: `wezterm.lua` calls `load()` first. It needs nothing but WezTerm, because
-- `spec` and `plugins.jetpack` are read before jetpack pins the plugins; for
-- the same reason an override file can only require `wezterm` at its top.

local wt = require "wezterm" ---@class Wezterm

---Value an `overrides/*.lua` file returns. Every field is optional. Files load
---in byte order of name before any plugin; later files win. Require only
---`wezterm` at the top of the file: anything else belongs inside `config`.
---
---### Example Usage
---~~~lua
------@type Override
---return {
---  log = { threshold = "DEBUG" },
---  plugins = { harbor = { sources = { projects = { roots = { "~/work" } } } } },
---  config = function(config)
---    config.font_size = 13
---  end,
---}
---~~~
---
---@class Override
---@field public spec?     (string|table)[]      jetpack spec entries: one for a listed plugin is merged into it, a new one is added.
---@field public log?      table                 warp log options (`enabled`, `threshold`, `sinks`), applied to every logger.
---@field public opts?     Opts                  This config's switches, deep-merged.
---@field public plugins?  table<string, table>  Setup options per plugin (`chord`, `harbor`, `mosaic`, ...), deep-merged over its defaults in `plugins.lua`.
---@field public mappings? table                 Passed to `chord.apply_overrides`: `keys`, `key_tables`, `enabled`.
---@field public config?   fun(config: table)    Runs last, on the finished config.

---@class Overrides
---@field files { name: string, value: Override }[] Loaded files, in load order.
local M = { files = {} }

---Expected type of each field an override file may return.
local FIELDS = {
  spec = "table",
  log = "table",
  opts = "table",
  plugins = "table",
  mappings = "table",
  config = "function",
}

local function warn(fmt, ...)
  wt.log_warn("[overrides] " .. fmt:format(...))
end

---Whether `v` is a table merged key by key; lists are replaced whole.
local function is_map(v)
  return type(v) == "table" and (next(v) == nil or v[1] == nil)
end

---Deep merge into a new table; later tables win, lists are replaced whole.
---@param ... table|nil
---@return table
local function merge(...)
  local out = {}
  for i = 1, select("#", ...) do
    for k, v in pairs(select(i, ...) or {}) do
      if is_map(v) and is_map(out[k]) then
        out[k] = merge(out[k], v)
      else
        out[k] = v
      end
    end
  end
  return out
end
M.merge = merge

---Every file's value for `field`, in load order.
---@param field string
---@return any[]
function M.list(field)
  local values = {}
  for _, file in ipairs(M.files) do
    if file.value[field] ~= nil then
      values[#values + 1] = file.value[field]
    end
  end
  return values
end

---`defaults` with every file's `field` deep-merged on top.
---@param field string
---@param defaults? table
---@return table
function M.merged(field, defaults)
  return merge(defaults, table.unpack(M.list(field)))
end

---Setup options for the wrapper `name`: `defaults` with every file's
---`plugins[name]` deep-merged on top.
---@param name string
---@param defaults? table
---@return table
function M.plugin(name, defaults)
  local values = {}
  for _, plugins in ipairs(M.list "plugins") do
    values[#values + 1] = plugins[name]
  end
  return merge(defaults, table.unpack(values))
end

---Plugin id of a jetpack spec entry, in the `owner/repo` form jetpack uses:
---a GitHub URL, a `.git` suffix, a trailing slash or other letter case name
---the same plugin.
---@param entry string|table
---@return string|nil
local function spec_id(entry)
  local id = type(entry) == "table" and (entry[1] or entry.url) or entry
  if type(id) ~= "string" then
    return nil
  end
  -- Lowercased, as jetpack compares them.
  return (
    id:lower():gsub("^https?://github%.com/", ""):gsub("/+$", ""):gsub("%.git$", "")
  )
end
M.spec_id = spec_id

---`defaults` with the files' `spec` entries: an entry for a listed plugin is
---merged into it, so a pinned `tag` keeps the default's `opts` and `config`;
---a new one is appended.
---@param defaults (string|table)[]
---@return (string|table)[]
function M.spec(defaults)
  local out, index = {}, {}
  for i, entry in ipairs(defaults) do
    out[i] = entry
    index[spec_id(entry) or i] = i
  end
  for _, entries in ipairs(M.list "spec") do
    for _, entry in ipairs(entries) do
      local i = index[spec_id(entry)]
      if i and type(out[i]) == "table" and type(entry) == "table" then
        out[i] = merge(out[i], entry)
      elseif i then
        out[i] = type(entry) == "string" and out[i] or entry
      else
        out[#out + 1] = entry
        index[spec_id(entry) or #out] = #out
      end
    end
  end
  return out
end

---Whether an `opts.events` switch is on: `{ enabled = true }`, or a plain
---boolean from an override.
---@param switch table|boolean|nil
---@return boolean
function M.is_on(switch)
  if type(switch) == "table" then
    return switch.enabled == true
  end
  return switch == true
end

---Read every `overrides/*.lua`. Call it from `wezterm.lua` itself:
---`wezterm.glob` yields, which fails inside a `require`.
function M.load()
  M.files = {}
  local paths = wt.glob(wt.config_dir .. "/overrides/*.lua")
  table.sort(paths)
  for _, path in ipairs(paths) do
    local name = path:match "([^/\\]+)%.lua$"
    if name:find(".", 1, true) then
      warn("%s: skipped; a name with a dot cannot be required", name)
    else
      local ok, value = pcall(require, "overrides." .. name)
      if not ok then
        wt.log_error(("[overrides] %s: %s"):format(name, tostring(value)))
      elseif type(value) ~= "table" then
        wt.log_error(
          ("[overrides] %s: must return a table, got %s"):format(name, type(value))
        )
      else
        local clean = {}
        for k, v in pairs(value) do
          if not FIELDS[k] then
            warn("%s: unknown field `%s` ignored", name, tostring(k))
          elseif type(v) ~= FIELDS[k] then
            warn("%s: `%s` must be a %s, got %s; ignored", name, k, FIELDS[k], type(v))
          else
            clean[k] = v
          end
        end
        M.files[#M.files + 1] = { name = name, value = clean }
      end
    end
  end
end

return M
