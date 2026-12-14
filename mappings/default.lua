---@module "mappings.default"
---@author sravioli
---@license GNU-GPLv2

local key = require "utils.chord" ---@class Chord
local modes = require "mappings.modes"

local Config = {}

Config.disable_default_key_bindings = false
Config.leader = { key = "Space", mods = "CTRL", timeout_milliseconds = 1500 }

-- The bindings live in mappings/modes.lua, which the help mode lists too.
key.maps(Config, modes.global())

return Config
