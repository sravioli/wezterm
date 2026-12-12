# Overrides

Put your changes here, in as many `.lua` files as you like: `fonts.lua`,
`work.lua`, `keys.lua`. Everything in this folder except this file is
gitignored, so `git pull` never touches it.

Files load in byte order, and later files win: digits sort before capitals,
and capitals before lowercase, so `90-work.lua` loads before `fonts.lua`.
Give every file a number to control the order: `10-fonts.lua`, `90-work.lua`.
A name cannot contain a dot.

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
    -- A scheme picked in lantern's picker wins over this until it is reset.
    kanagawa = { scheme = "dragon" },
  },

  -- jetpack spec entries. One for a listed plugin is merged into it, so a
  -- pinned `tag` keeps that plugin's setup; a new one is added.
  -- `plugins.jetpack` sets jetpack's other options (picker, ...), but not
  -- `root`: wezterm.lua clones jetpack itself to the default root.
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
