---@module "opts"

---This config's switches. `opts` in an override file is deep-merged on top.
---@class Opts
---@field public utils?  Opts.Utils
---@field public config? Opts.Config
---@field public events? Opts.Events
local opts = {
  utils = require "opts.utils",
  config = require "opts.config",
  events = require "opts.events",
}

return require("utils.overrides").merged("opts", opts)
