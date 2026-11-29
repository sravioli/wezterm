---@module "opts"

---@class Opts
local opts = {
  utils = require "opts.utils",
  config = require "opts.config",
  events = require "opts.events",
}

return require("utils.overrides").merged("opts", opts)
