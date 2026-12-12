local Opts = require("opts").events ---@class Opts.Events

---Whether an event switch is on: `{ enabled = true }`, or a plain boolean.
local function on(v)
  if type(v) == "table" then
    return v.enabled == true
  end
  return v == true
end

if on(Opts.augment_command_palette) then
  require "events.augment-command-palette"
end

if on(Opts.new_tab_button_click) then
  require "events.new-tab-button-click"
end

if on(Opts.format_window_title) then
  require "events.format-window-title"
end
