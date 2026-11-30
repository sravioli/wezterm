---@module "opts.events"

---Event handlers to register; each one is skipped when not `enabled`.
---@class Opts.Events
---@field public augment_command_palette? Opts.Events.Base
---@field public format_window_title?     Opts.Events.Base
---@field public new_tab_button_click?    Opts.Events.Base
---@field public update_status?           Opts.Events.Base
---
---@class Opts.Events.Base
---@field public enabled? boolean Whether the event is enabled.

return {
  augment_command_palette = { enabled = true },
  format_window_title = { enabled = true },
  new_tab_button_click = { enabled = true },
  update_status = { enabled = true },
}
