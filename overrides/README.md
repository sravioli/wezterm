# Overrides

Put your changes here, in as many `.lua` files as you like: `fonts.lua`,
`work.lua`, `keys.lua`. Everything in this folder except this file is
gitignored, so `git pull` never touches it.

Files load in name order, and later files win. Prefix a name to control the
order: `90-work.lua` loads after `fonts.lua`. A name cannot contain a dot.

Each file returns a table with any of these fields:

```lua
local wezterm = require "wezterm"

---@type Override
return {
  -- warp log options, for this config and every plugin.
  log = { threshold = "DEBUG" },

  -- This config's switches (see opts/), deep-merged.
  opts = { events = { format_window_title = { enabled = false } } },

  -- A plugin's setup options, deep-merged over its defaults in plugins.lua.
  -- Lists, such as `roots`, are replaced whole.
  plugins = {
    harbor = { sources = { projects = { roots = { "~/work", "~/oss" } } } },
    mosaic = { position = "top" },
    kanagawa = { scheme = "dragon" },
  },

  -- jetpack spec entries. One for a listed plugin replaces it; a new one is
  -- added. `plugins.jetpack` sets jetpack's other options (picker, ...).
  spec = {
    { "sravioli/chord.wz", tag = "1.3.0" },
    "someone/extra.wz",
  },

  -- Key bindings, in chord's override format.
  mappings = {
    keys = {
      override = {
        ["<leader>t"] = { wezterm.action.SpawnTab "CurrentPaneDomain", "new tab" },
      },
      disable = { "<leader>b" },
    },
  },

  -- Runs last, on the finished config. Anything WezTerm accepts goes here,
  -- events included.
  config = function(config)
    config.font_size = 13
    wezterm.on("gui-startup", function() end)
  end,
}
```

Require only `wezterm` at the top of a file. These files load before jetpack
pins the plugins, so a top-level `require "harbor.api"` fails. Require
anything else inside `config`.
