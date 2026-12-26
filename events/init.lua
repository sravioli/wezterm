local Opts = require("opts").events ---@class Opts.Events
local is_on = require("utils.overrides").is_on

if is_on(Opts.augment_command_palette) then
  require "events.augment-command-palette"
end

if is_on(Opts.new_tab_button_click) then
  require "events.new-tab-button-click"
end

if is_on(Opts.format_window_title) then
  require "events.format-window-title"
end
