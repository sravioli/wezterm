-- jetpack loads from its own clone, pinned in jetpack-lock.json like every other
-- plugin; it installs the rest and redirects every later `wezterm.plugin.require`
-- to their pinned clones. The clone and `setup` run git, which needs the config's
-- own coroutine: not inside a `require`.
local wt = require "wezterm" ---@class Wezterm
local jetpack_dir = (os.getenv "XDG_DATA_HOME" or (wt.home_dir .. "/.local/share"))
  .. "/wezterm/jetpack/sravioli__jetpack.wz"
local f = io.open(jetpack_dir .. "/plugin/init.lua")
if f then
  f:close()
else
  wt.run_child_process {
    "git",
    "clone",
    "--branch",
    "0.2.0",
    "https://github.com/sravioli/jetpack.wz",
    jetpack_dir,
  }
end
package.path = jetpack_dir
  .. "/plugin/?.lua;"
  .. jetpack_dir
  .. "/plugin/?/init.lua;"
  .. package.path

local jetpack = require "plugs.jetpack"
jetpack.setup {
  spec = {
    { "sravioli/jetpack.wz", version = "^0.2" },
    "sravioli/warp.wz",
    "sravioli/warden.wz",
    "sravioli/beacon.wz",
    "sravioli/chord.wz",
    {
      "sravioli/lantern.wz",
      config = function(_, c)
        require("plugs.lantern").rekindle(c)
      end,
    },
    {
      "sravioli/harbor.wz",
      config = function(_, c)
        require("plugs.harbor").apply_to_config(c)
      end,
    },
    "sravioli/memo.wz",
    {
      "sravioli/mosaic.wz",
      config = function(_, c)
        if require("opts").events.update_status.enabled then
          require("plugs.mosaic").apply_to_config(c)
        end
      end,
    },
    "sravioli/sigil.wz",
    "sravioli/stargaze.wz",
    "kanagawa-community/wezterm",
  },
}

require "events"

require "plugs.beacon"
require "plugs.stargaze"

local chord = require "plugs.chord" ---@class Chord

---@class Configuration
local config = require("config")
  :add(require "mappings.default")
  :add(require("mappings.modes").config)
  :init()

-- Before harbor's `apply_to_config`, which jetpack runs below.
chord.use_harbor_status_hints()
-- Runs the specs' `config` in spec order: lantern, harbor, mosaic.
jetpack.apply_to_config(config)

local ok, overrides = pcall(require, "overrides.mappings")
if ok then
  chord.apply_overrides(config, overrides)
end

chord.apply(config)

return config
