---@module "plugins"
---@author sravioli
---@license GNU-GPLv3

-- The plugins jetpack pins, and how each is set up. jetpack runs, in this
-- order, every `opts` through the plugin's `setup` (or `init`) inside
-- `jetpack.setup`, then every `config` inside `jetpack.apply_to_config`.
-- `opts` are functions: they run after pinning, so they may require modules,
-- and they merge the `plugins.<name>` overrides over the defaults here.

local overrides = require "utils.overrides"

---`opts` for `name`: `defaults()` with the `plugins.<name>` overrides on top.
---@param name string
---@param defaults? fun(): table
---@return fun(): table
local function opts(name, defaults)
  return function()
    return overrides.plugin(name, defaults and defaults())
  end
end

return {
  { "sravioli/jetpack.wz", version = "^0.3" },
  {
    "sravioli/warp.wz",
    init = function(warp)
      -- Global: reaches every logger made through warp, the plugins' too.
      warp.log.setup(overrides.merged("log", {
        enabled = true,
        threshold = "INFO",
        sinks = { default_enabled = true },
      }))
      warp.ribbon.setup(overrides.plugin "ribbon")
    end,
  },
  "sravioli/warden.wz",
  {
    "sravioli/beacon.wz",
    -- Watch every plugin installed from GitHub: its clone's tag is the
    -- installed version. No toasts; the status bar's beacon.update shows
    -- what can update.
    init = function(beacon)
      local first = true
      for _, plugin in ipairs(require("wezterm").plugin.list()) do
        local repository =
          tostring(plugin.url):match "^https://github%.com/([^/]+/[^/]+)$"
        if repository then
          repository = repository:gsub("%.git$", "")
          local o = overrides.plugin("beacon", {
            repository = repository,
            dir = plugin.plugin_dir,
            name = (repository:match "[^/]+$"):gsub("%.wz$", ""),
            notify = false,
          })
          if first then
            first = not beacon.setup(o)
          else
            beacon.watch(o)
          end
        end
      end
    end,
  },
  {
    "sravioli/chord.wz",
    opts = opts("chord", function()
      return {
        command = {
          desc = "key search",
          include_defaults = true,
          style = { enabled = true, formatter = "ribbon", mode_fg = "#1a1b26" },
        },
      }
    end),
  },
  {
    "sravioli/lantern.wz",
    opts = opts("lantern", function()
      return {
        default_font = require "config.font",
        color = {
          opacity = require("opts").config.color.opacity,
          -- The new-tab button follows the mosaic preset, also on scheme switches.
          set_tab_button = function(cfg, theme)
            require("mosaic.api").set_new_tab_button(cfg, theme)
          end,
        },
      }
    end),
    config = function(lantern, c)
      lantern.rekindle(c)
    end,
  },
  {
    "sravioli/harbor.wz",
    opts = opts("harbor", function()
      return {
        picker = { hint_position = "status" },
        sources = { projects = { roots = { "~/source" } } },
      }
    end),
    config = function(harbor, c)
      harbor.apply_to_config(c)
    end,
  },
  "sravioli/memo.wz",
  {
    "sravioli/mosaic.wz",
    opts = opts("mosaic", function()
      return (require "opts.statusbar")
    end),
    config = function(mosaic, c)
      if require("opts").events.update_status.enabled then
        mosaic.apply_to_config(c)
      end
    end,
  },
  { "sravioli/sigil.wz", opts = opts "sigil" },
  {
    "sravioli/stargaze.wz",
    opts = opts("stargaze", function()
      return { unstar_on_uninstall = true }
    end),
  },
  "kanagawa-community/wezterm",
}
