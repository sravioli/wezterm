-- jetpack loads from its own clone, made here at the release jetpack-lock.json
-- records (spec/config_spec.lua checks that they agree). It installs the rest
-- and redirects every later `wezterm.plugin.require` to their pinned clones. The
-- clone and `setup` run git, which needs the config's own coroutine: not inside
-- a `require`.
local wt = require "wezterm" ---@class Wezterm
-- jetpack's own default root (jetpack/config.lua `default_root`), so jetpack
-- loads from the clone it manages.
local windows = string.sub(package.config, 1, 1) == "\\"
local data
if windows then
  data = os.getenv "LOCALAPPDATA" or os.getenv "APPDATA"
else
  data = os.getenv "XDG_DATA_HOME"
end
data = data or (wt.home_dir .. (windows and "/AppData/Local" or "/.local/share"))
local jetpack_dir = data:gsub("\\", "/"):gsub("/+$", "")
  .. "/wezterm/jetpack/sravioli__jetpack.wz"
local function installed()
  local f = io.open(jetpack_dir .. "/plugin/init.lua")
  return f ~= nil and f:close()
end
if not installed() then
  -- Cloned aside, then renamed: an interrupted clone, or another WezTerm
  -- launching at the same time, never leaves a partial `jetpack_dir`.
  local tmp = jetpack_dir .. ".tmp-" .. os.time() .. tostring({}):gsub("%W", "")
  local ok, _, err = wt.run_child_process {
    "git",
    "clone",
    "--branch",
    "0.4.0",
    "https://github.com/sravioli/jetpack.wz",
    tmp,
  }
  if not ok then
    error("jetpack bootstrap: git clone failed: " .. tostring(err))
  end
  local renamed, why
  -- Retried: on Windows a virus scanner can hold the new files for a moment.
  for _ = 1, 5 do
    renamed, why = os.rename(tmp, jetpack_dir)
    if renamed or installed() then
      break
    end
    wt.sleep_ms(200)
  end
  if not renamed then
    wt.run_child_process(
      windows and { "cmd.exe", "/c", "rmdir", "/s", "/q", (tmp:gsub("/", "\\")) }
        or { "rm", "-rf", tmp }
    )
    -- Not an error when another launch finished first.
    if not installed() then
      error(
        ("jetpack bootstrap: %s\nDelete %s and restart WezTerm."):format(
          tostring(why),
          jetpack_dir
        )
      )
    end
  end
end
package.path = jetpack_dir
  .. "/plugin/?.lua;"
  .. jetpack_dir
  .. "/plugin/?/init.lua;"
  .. package.path

-- Only reads the override files; nothing is applied here. They are read first
-- because the spec and every plugin setup need them, and each value is merged
-- over the defaults where it is used, so the overrides always win.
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
