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
    "0.3.0",
    "https://github.com/sravioli/jetpack.wz",
    jetpack_dir,
  }
end
package.path = jetpack_dir
  .. "/plugin/?.lua;"
  .. jetpack_dir
  .. "/plugin/?/init.lua;"
  .. package.path

-- Before any plugin loads: override files feed the spec and every setup.
local overrides = require "utils.overrides"
overrides.load()

local jetpack = require "jetpack.api"
jetpack.setup(overrides.plugin("jetpack", { spec = overrides.spec(require "plugins") }))

require "events"

local chord = require "utils.chord" ---@class Chord

---@class Configuration
local config = require("config")
  :add(require "mappings.default")
  :add(require("mappings.modes").config)
  :init()

-- Before harbor's `apply_to_config`, which jetpack runs below.
chord.use_harbor_status_hints()
-- Runs the specs' `config` (plugins.lua) in order: lantern, harbor, mosaic.
jetpack.apply_to_config(config)

for _, mappings in ipairs(overrides.list "mappings") do
  chord.apply_overrides(config, mappings)
end

chord.apply(config)

for _, configure in ipairs(overrides.list "config") do
  configure(config)
end

return config
