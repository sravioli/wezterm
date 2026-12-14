---@module "mappings.modes"
---@author sravioli
---@license GNU-GPLv2

---@diagnostic disable-next-line: undefined-field
local act = require("wezterm").action
local icon = require("sigil.api").symbol "Modes"
local key = require "utils.chord" ---@class Chord
local lantern = require "lantern.api" ---@class Lantern

-- selene: allow(incorrect_standard_library_use)
---@diagnostic disable-next-line: deprecated
local tunpack = unpack or table.unpack

local M = {}

---The launcher's options, shared with events/new-tab-button-click.lua.
M.launcher = { title = "  Select/Search:", flags = "FUZZY|LAUNCH_MENU_ITEMS|DOMAINS" }

local function hint_page(direction)
  return act.Multiple {
    key.hint_action(nil, direction),
    act.EmitEvent "chord-hint-page-changed",
  }
end

local function native_mode(name, enter, spec)
  local mode = key.mode(name, spec)

  function mode.activate(_, lhs, desc)
    return key.key(lhs, enter(), desc)
  end

  return mode
end

-- {{{1 COPY MODE
M.copy = native_mode("copy_mode", function()
  return act.ActivateCopyMode
end, function(theme)
  return {
    meta = { i = icon.copy, txt = "COPY", bg = theme.brights[3], pad = 5 },
    keys = {
      { "<ESC>", act.CopyMode "Close", "exit" },
      { "<C-S-A-Left>", hint_page(-1), "" },
      { "<C-S-A-Right>", hint_page(1), "" },
      {
        "y",
        act.Multiple {
          { CopyTo = "ClipboardAndPrimarySelection" },
          { CopyMode = "Close" },
        },
        "copy selection",
      },

      ---motion
      { "h", act.CopyMode "MoveLeft", "left" },
      { "j", act.CopyMode "MoveDown", "down" },
      { "k", act.CopyMode "MoveUp", "up" },
      { "l", act.CopyMode "MoveRight", "right" },
      { "b", act.CopyMode "MoveBackwardWord", "word ←" },
      { "e", act.CopyMode "MoveForwardWordEnd", "word end" },
      { "w", act.CopyMode "MoveForwardWord", "word →" },
      { "<Tab>", act.CopyMode "MoveForwardWord", "forward" },
      { "<S-Tab>", act.CopyMode "MoveBackwardWord", "backward" },
      { "<CR>", act.CopyMode "MoveToStartOfNextLine", "next line" },
      { "0", act.CopyMode "MoveToStartOfLine", "line start" },
      { "<S-$>", act.CopyMode "MoveToEndOfLineContent", "line end" },
      { "^", act.CopyMode "MoveToStartOfLineContent", "" },
      { "G", act.CopyMode "MoveToScrollbackBottom", "bot" },
      { "g", act.CopyMode "MoveToScrollbackTop", "top" },
      { "H", act.CopyMode "MoveToViewportTop", "view top" },
      { "M", act.CopyMode "MoveToViewportMiddle", "view mid" },
      { "L", act.CopyMode "MoveToViewportBottom", "view bot" },
      { "<C-d>", act.CopyMode { MoveByPage = 0.5 }, "scroll ↓" },
      { "<C-u>", act.CopyMode { MoveByPage = -0.5 }, "scroll ↑" },

      ---jump
      { ",", act.CopyMode "JumpReverse", "repeat ←" },
      { ";", act.CopyMode "JumpAgain", "repeat" },
      { "F", act.CopyMode { JumpBackward = { prev_char = false } }, "" },
      { "f", act.CopyMode { JumpForward = { prev_char = false } }, "" },
      { "T", act.CopyMode { JumpBackward = { prev_char = true } }, "" },
      { "t", act.CopyMode { JumpForward = { prev_char = true } }, "" },

      ---selection
      { "<Space>", act.CopyMode { SetSelectionMode = "Cell" }, "" },
      { "V", act.CopyMode { SetSelectionMode = "Line" }, "line mode" },
      { "v", act.CopyMode { SetSelectionMode = "Cell" }, "cell mode" },
      { "<C-v>", act.CopyMode { SetSelectionMode = "Block" }, "block mode" },
      { "O", act.CopyMode "MoveToSelectionOtherEndHoriz", "other end h" },
      { "o", act.CopyMode "MoveToSelectionOtherEnd", "other end" },
    },
  }
end) -- }}}

-- {{{1 SEARCH MODE
M.search = native_mode("search_mode", function()
  return act.Search "CurrentSelectionOrEmptyString"
end, function(theme)
  return {
    meta = { i = icon.search, txt = "SEARCH", bg = theme.brights[4], pad = 5 },
    keys = {
      { "<ESC>", act.CopyMode "Close", "exit" },
      { "<C-S-A-Left>", hint_page(-1), "" },
      { "<C-S-A-Right>", hint_page(1), "" },
      { "<C-n>", act.CopyMode "NextMatch", "next" },
      { "<C-N>", act.CopyMode "PriorMatch", "prev" },
      { "<C-r>", act.CopyMode "CycleMatchType", "cycle type" },
      { "<C-u>", act.CopyMode "ClearPattern", "clear" },
      { "<PageUp>", act.CopyMode "PriorMatchPage", "prev page" },
      { "<PageDown>", act.CopyMode "NextMatchPage", "next page" },
      { "<Up>", act.CopyMode "PriorMatch", "prev" },
      { "<Down>", act.CopyMode "NextMatch", "next" },
    },
  }
end) -- }}}

-- {{{1 FONT MODE
M.font = key.mode("font_mode", function(theme)
  return {
    meta = { i = icon.font, txt = "FONT", bg = theme.ansi[7], pad = 4 },
    keys = {
      { "<ESC>", "PopKeyTable", "exit" },
      { "<C-S-A-Left>", hint_page(-1), "" },
      { "<C-S-A-Right>", hint_page(1), "" },
      { "+", act.IncreaseFontSize, "increase size" },
      { "-", act.DecreaseFontSize, "decrease size" },
      { "0", act.ResetFontSize, "reset size" },
    },
  }
end) -- }}}

-- {{{1 WINDOW MODE
M.window = key.mode("window_mode", function(theme)
  return {
    meta = { i = icon.window, txt = "WINDOW", bg = theme.ansi[6], pad = 4 },
    keys = {
      { "<ESC>", "PopKeyTable", "exit" },
      { "<C-S-A-Left>", hint_page(-1), "" },
      { "<C-S-A-Right>", hint_page(1), "" },
      { "q", act.CloseCurrentPane { confirm = true }, "close" },

      ---pane navigation
      { "h", act.ActivatePaneDirection "Left", "left" },
      { "j", act.ActivatePaneDirection "Down", "down" },
      { "k", act.ActivatePaneDirection "Up", "up" },
      { "l", act.ActivatePaneDirection "Right", "right" },
      { "<Left>", act.ActivatePaneDirection "Left", "" },
      { "<Down>", act.ActivatePaneDirection "Down", "" },
      { "<Up>", act.ActivatePaneDirection "Up", "" },
      { "<Right>", act.ActivatePaneDirection "Right", "" },

      ---splits
      { "v", act.SplitHorizontal { domain = "CurrentPaneDomain" }, "vsplit" },
      { "s", act.SplitVertical { domain = "CurrentPaneDomain" }, "hsplit" },

      ---pane management
      { "p", act.PaneSelect, "pick" },
      { "x", act.PaneSelect { mode = "SwapWithActive" }, "swap" },
      { "o", act.TogglePaneZoomState, "toggle zoom" },

      ---resize
      { "<", act.AdjustPaneSize { "Left", 2 }, "resize ←" },
      { "<S-gt>", act.AdjustPaneSize { "Right", 2 }, "resize →" },
      { "+", act.AdjustPaneSize { "Up", 2 }, "resize ↑" },
      { "-", act.AdjustPaneSize { "Down", 2 }, "resize ↓" },
    },
  }
end) -- }}}

-- {{{1 HELP MODE
-- Shows the global bindings: the same list mappings/default.lua binds.
M.help = key.mode("help_mode", function(theme)
  return {
    meta = { i = icon.help, txt = "HELP", bg = theme.ansi[5], pad = 5 },
    keys = {
      { "<ESC>", "PopKeyTable", "exit" },
      { "<C-S-A-Left>", hint_page(-1), "" },
      { "<C-S-A-Right>", hint_page(1), "" },
      tunpack(M.global()),
    },
  }
end) -- }}}

-- {{{1 LANTERN MODE
M.lantern = key.mode("lantern_mode", function(theme)
  return {
    meta = { i = icon.lantern, txt = "LANTERN", bg = theme.ansi[2], pad = 3 },
    keys = {
      { "<ESC>", "PopKeyTable", "exit" },
      { "<C-S-A-Left>", hint_page(-1), "" },
      { "<C-S-A-Right>", hint_page(1), "" },
      { "c", lantern.light.colorscheme(), "colorscheme" },
      { "f", lantern.light.font(), "font" },
      { "s", lantern.light.font_size(), "font size" },
      { "l", lantern.light.font_leading(), "line height" },
      { "g", lantern.light.gpu(), "GPU" },
      { "o", lantern.light.window_opacity(), "window opacity" },
      { "p", lantern.light.window_padding(), "window padding" },
      { "u", lantern.light.cursor_style(), "cursor style" },
      { "i", lantern.light.inactive_pane_opacity(), "inactive pane opacity" },
      { "a", lantern.light.font_ligatures(), "font ligatures" },
      { "t", lantern.light.tab_bar_style(), "tab bar style" },
    },
  }
end) -- }}}

-- Actions that register callbacks, made once per config load: the help
-- mode's definition can be resolved again while the bar draws.
local actions
local function global_actions()
  if not actions then
    local harbor = require("harbor.api").action
    actions = {
      pick = harbor.pick(),
      previous = harbor.previous(),
      quit = harbor.quit(),
      jetpack = require("jetpack.api").action.open(),
    }
  end
  return actions
end

---The global bindings, as new entry tables on every call: bound by
---mappings/default.lua and listed by the help mode.
---@return table[]
function M.global()
  local a = global_actions()
  local list = {
    { "<C-Tab>", act.ActivateTabRelative(1), "next tab" },
    { "<C-S-Tab>", act.ActivateTabRelative(-1), "prev tab" },
    { "<M-CR>", act.ToggleFullScreen, "fullscreen" },

    -- ── Clipboard ───────────────────────────────────────────────────────────
    { "<C-S-c>", act.CopyTo "Clipboard", "copy" },
    { "<C-S-v>", act.PasteFrom "Clipboard", "paste" },
    { "<C-S-Insert>", act.PasteFrom "PrimarySelection", "" },
    { "<C-Insert>", act.CopyTo "PrimarySelection", "" },

    -- ── UI ──────────────────────────────────────────────────────────────────
    { "<C-S-f>", act.Search "CurrentSelectionOrEmptyString", "search" },
    { "<C-S-k>", act.ClearScrollback "ScrollbackOnly", "clear scrollback" },
    { "<C-S-l>", act.ShowDebugOverlay, "debug overlay" },
    { "<C-S-p>", act.ActivateCommandPalette, "command palette" },
    { "<C-S-r>", act.ReloadConfiguration, "reload config" },
    { "<C-S-z>", act.TogglePaneZoomState, "toggle zoom" },
    { "<C-S-Space>", act.QuickSelect, "quick select" },
    -- Shifted, as WezTerm's defaults: bare PageUp/PageDown belong to the
    -- program in the pane (less, nvim, htop).
    { "<S-PageUp>", act.ScrollByPage(-1), "" },
    { "<S-PageDown>", act.ScrollByPage(1), "" },

    { "<C-S-n>", act.SpawnWindow, "new window" },
    { "<C-S-t>", act.SpawnTab "CurrentPaneDomain", "new tab" },
    { "<C-S-w>", act.CloseCurrentTab { confirm = true }, "close tab" },
    { "<S-M-t>", act.ShowLauncherArgs(M.launcher), "launcher" },
    {
      "<C-S-u>",
      act.CharSelect { copy_on_select = true, copy_to = "ClipboardAndPrimarySelection" },
      "char select",
    },

    { '<C-S-">', act.SplitHorizontal { domain = "CurrentPaneDomain" }, "vsplit" },
    { "<C-S-%>", act.SplitVertical { domain = "CurrentPaneDomain" }, "hsplit" },
    { "<C-M-h>", act.ActivatePaneDirection "Left", "move left" },
    { "<C-M-j>", act.ActivatePaneDirection "Down", "move down" },
    { "<C-M-k>", act.ActivatePaneDirection "Up", "move up" },
    { "<C-M-l>", act.ActivatePaneDirection "Right", "move right" },

    M.help:activate("<leader>h", "help mode", { one_shot = true }),
    M.window:activate("<leader>w", "window mode"),
    M.font:activate("<leader>f", "font mode"),
    M.copy:activate("<leader>c", "copy mode"),
    M.search:activate("<leader>s", "search mode"),
    M.lantern:activate("<leader>p", "lantern mode", { one_shot = true }),

    -- ── Harbor ──────────────────────────────────────────────────────────────
    { "<leader>o", a.pick, "harbor picker" },
    { "<leader>b", a.previous, "previous workspace" },
    { "<C-S-q>", a.quit, "save workspaces and quit" },

    -- ── Jetpack ─────────────────────────────────────────────────────────────
    { "<leader>j", a.jetpack, "jetpack picker" },
  }
  -- ── Tab activation via Shift+F1 to Shift+F24 ──────────────────────────────
  for i = 1, 24 do
    list[#list + 1] = { "<S-F" .. i .. ">", act.ActivateTab(i - 1), "activate tab " .. i }
  end
  return list
end

function M.all()
  return {
    M.copy,
    M.search,
    M.font,
    M.window,
    M.help,
    M.lantern,
  }
end

function M.config()
  local Config = {}

  key.tables(Config, M.all())

  return Config
end

return M
