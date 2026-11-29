---@meta Override
error "cannot require a meta file!"

-- luacheck: push ignore 631 (line is too long)

---Value an `overrides/*.lua` file returns. Every field is optional. Files load
---in name order before any plugin; later files win. Require only `wezterm` at
---the top of the file: anything else belongs inside `config`.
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
---@field public spec?     (string|table)[]                    jetpack spec entries: one for a listed plugin replaces it, a new one is added.
---@field public log?      table                               warp log options (`enabled`, `threshold`, `sinks`), applied to every logger.
---@field public opts?     Opts                                This config's switches, deep-merged.
---@field public plugins?  table<string, table>                Setup options per plugin (`chord`, `harbor`, `mosaic`, ...), deep-merged over its defaults in `plugins.lua`.
---@field public mappings? table                               Passed to `chord.apply_overrides`: `keys`, `key_tables`, `enabled`.
---@field public config?   fun(config: table)                  Runs last, on the finished config.

-- luacheck: pop
