---@module "events.new-tab-button-click"

local wt = require "wezterm" ---@class Wezterm

wt.on("new-tab-button-click", function(window, pane, button, default_action)
  if default_action and button == "Left" then
    window:perform_action(default_action, pane)
  end

  if default_action and button == "Right" then
    -- The launcher <S-M-t> opens, required here: events load before mappings.
    window:perform_action(
      wt.action.ShowLauncherArgs(require("mappings.modes").launcher),
      pane
    )
  end
  return false
end)
