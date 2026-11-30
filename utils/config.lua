---@module "utils.config"

local Opts = require("opts").utils.config ---@class Opts.Utils.Config

---Collect and merge configuration modules into a final WezTerm config object.
---Uses the WezTerm config builder, with strict mode, when `opts.utils.config.builder` enables it.
---
---### Example Usage
---~~~lua
---local Config = require "utils.config"
---local config = Config:add "config.appearance":add "config.font":init()
---~~~
---
---@class Configuration
---@field public modules table[] Ordered list of configuration modules to merge.
---@field public log     Log     Logger for the configuration utility.
local M = {
  modules = {},
  log = require("warp.api").log.new "Config",
}
M.__index = M

---Clear the module load queue.
---@return table self
function M:reset()
  self.modules = {}
  return self
end

---Add a module to the load queue.
---@param name_or_module string|table|fun(): table
---@return table self
function M:add(name_or_module)
  local spec = name_or_module

  if type(spec) == "string" then
    local ok, result = pcall(require, spec)
    if not ok then
      M.log:error("Could not load module: %s. Stacktrace:\n" .. result, spec)
      return self
    end
    spec = result
  end

  if type(spec) == "function" then
    spec = spec()
  end

  if type(spec) == "table" then
    table.insert(self.modules, spec)
  end

  return self
end

---Merge queued modules and return the final config.
function M:init()
  local final_config = {}

  -- Shallow merge: each module owns its keys.
  for i = 1, #self.modules do
    local mod = self.modules[i]
    for k, v in pairs(mod) do
      final_config[k] = v
    end
  end

  local wt = require "wezterm"
  if Opts.builder.enabled then
    if wt.config_builder then
      local builder = wt.config_builder()
      for k, v in pairs(final_config) do
        builder[k] = v
      end

      if Opts.builder.strict_mode then
        pcall(function()
          builder:set_strict_mode(true)
        end)
      end
      return builder
    end
  end

  return final_config
end

return M
