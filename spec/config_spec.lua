-- Specs for this config's own logic: override merging and tab titles.
-- Run from the repository root with `busted`. warp's real filesystem and
-- string modules load from the jetpack clone, over a stub `wezterm`.

local home = (os.getenv "HOME" or ""):gsub("/+$", "")
local data = os.getenv "XDG_DATA_HOME" or (home .. "/.local/share")
package.path = ("%s/wezterm/jetpack/sravioli__warp.wz/plugin/?.lua;"):format(data)
  .. package.path

local function utf8_take(s, n, from_end)
  local chars = {}
  for _, c in utf8.codes(s) do
    chars[#chars + 1] = utf8.char(c)
  end
  local first = from_end and math.max(#chars - n + 1, 1) or 1
  local last = from_end and #chars or math.min(n, #chars)
  return table.concat(chars, "", first, last)
end

package.loaded.wezterm = {
  home_dir = home,
  target_triple = "x86_64-unknown-linux-gnu",
  config_dir = ".",
  column_width = function(s)
    return utf8.len(s) or #s
  end,
  truncate_right = function(s, n)
    return utf8_take(s, n)
  end,
  truncate_left = function(s, n)
    return utf8_take(s, n, true)
  end,
  log_warn = function() end,
  log_error = function() end,
}

describe("overrides.spec", function()
  local overrides = require "utils.overrides"
  local function opts() end
  local defaults = {
    { "sravioli/chord.wz", version = "^1.3", opts = opts },
    { "sravioli/mosaic.wz", version = "^1.0" },
  }

  local function with(spec)
    overrides.files = { { name = "test", value = { spec = spec } } }
    return overrides.spec(defaults)
  end

  it("merges a pin into the listed entry, keeping its setup", function()
    local out = with { { "sravioli/chord.wz", tag = "1.3.0" } }
    assert.are.equal(2, #out)
    assert.are.equal("1.3.0", out[1].tag)
    assert.are.equal(opts, out[1].opts)
  end)

  it("matches URL and .git forms of a listed plugin", function()
    local out = with {
      { url = "https://github.com/sravioli/mosaic.wz", tag = "1.0.1" },
      "Sravioli/Chord.wz.git",
    }
    assert.are.equal(2, #out)
    assert.are.equal("1.0.1", out[2].tag)
    assert.are.equal(opts, out[1].opts)
  end)

  it("appends a new plugin", function()
    assert.are.equal(3, #with { "someone/extra.wz" })
  end)

  it("turns on a plugin listed as disabled, like stargaze", function()
    defaults[3] = { "sravioli/stargaze.wz", enabled = false, opts = opts }
    local out = with { { "sravioli/stargaze.wz", enabled = true } }
    defaults[3] = nil
    assert.are.equal(3, #out)
    assert.is_true(out[3].enabled)
    assert.are.equal(opts, out[3].opts)
  end)
end)

describe("overrides.is_on", function()
  it("reads a table switch and a plain boolean", function()
    local is_on = require("utils.overrides").is_on
    assert.is_true(is_on(true))
    assert.is_true(is_on { enabled = true })
    assert.is_false(is_on(false))
    assert.is_false(is_on { enabled = false })
    assert.is_false(is_on(nil))
  end)
end)

describe("tab title", function()
  package.loaded["sigil.api"] = {
    symbols = function()
      return { Folder = "D" }
    end,
    get = function(name)
      local bare = name:gsub("^.*[/\\]", ""):lower():gsub("%.exe$", "")
      return ({ fish = 1, bash = 1, sh = 1, pwsh = 1, cmd = 1, nvim = 1 })[bare]
    end,
    icon = function(name)
      return "<" .. name:gsub("^.*[/\\]", ""):lower():gsub("%.exe$", "") .. ">"
    end,
  }
  package.loaded["warp.api"] = {
    filesystem = require "warp.filesystem",
    string = require "warp.string",
  }
  local title = require "utils.tab-title"

  local function tab(pane_title, pane)
    pane = pane or {}
    pane.title = pane_title
    pane.foreground_process_name = pane.foreground_process_name or ""
    return { tab_title = "", active_pane = pane }
  end

  it("collapses home only where it starts a path", function()
    local name = home:match "[^/]+$"
    local t = ("fish in %s/src/%s-tools"):format(home, name)
    assert.are.equal(("<fish> in ~/src/%s-tools"):format(name), title(tab(t), 80))
    assert.are.equal("<fish> in /homex/a", title(tab "fish in /homex/a", 80))
  end)

  it("shows the home icon for a shell at home", function()
    local name = home:match "[^/]+$"
    assert.are.equal("<fish> in 󰋜 ", title(tab("fish in " .. name), 80))
    local elsewhere = { current_working_dir = { file_path = "/" .. name } }
    assert.are.equal("<fish> in " .. name, title(tab("fish in " .. name, elsewhere), 80))
  end)

  it("treats Windows shells as shells", function()
    local pane = { current_working_dir = { file_path = "/tmp/work" } }
    assert.are.equal("<pwsh> in /tmp/work", title(tab("pwsh.exe", pane), 80))
  end)

  it("asks the pane for the folder of a bare shell title", function()
    local pane = { current_working_dir = { file_path = "/tmp/work" } }
    assert.are.equal("<fish> in /tmp/work", title(tab("fish", pane), 80))
    assert.are.equal("<fish>", title(tab "fish", 80))
  end)

  it("survives a pane with no cwd", function()
    local pane = { foreground_process_name = "/usr/bin/nvim" }
    assert.are.equal("<nvim> (D )", title(tab("nvim", pane), 80))
  end)

  it("detects nvim by the process itself", function()
    local win = { foreground_process_name = [[C:\Tools\nvim.exe]] }
    assert.are.equal("<nvim> (D )", title(tab("nvim.exe", win), 80))
    local other = { foreground_process_name = "/opt/nvim-dev/bin/lua" }
    assert.are_not.equal("<nvim> (D )", title(tab("lua", other), 80))
  end)

  it("keeps the end of a long path", function()
    local out = title(tab "fish in /a/b/c/d/e/f/g/target", 20)
    assert.is_truthy(out:find "target$")
  end)

  it("strips control characters", function()
    assert.is_nil(title(tab "x\27[31my", 80):find "%c")
  end)

  it("shows a name the user gave the tab as typed", function()
    local named = tab "fish"
    named.tab_title = "nvim notes"
    assert.are.equal("nvim notes", title(named, 80))
  end)

  it("keeps the program's name beside its icon", function()
    assert.are.equal("<nvim> nvim notes", title(tab "nvim notes", 80))
  end)

  it("shows a script as a title, not as the shell's folder", function()
    for _, text in ipairs { "bash deploy.sh", "bash ~/deploy.sh", "sh build.sh --all" } do
      assert.are.equal(("<%s> %s"):format(text:match "^%S+", text), title(tab(text), 80))
    end
    assert.are.equal("<bash> setup-bash", title(tab "setup-bash", 80))
    assert.are.equal("<fish> in ~/.ssh", title(tab "fish ~/.ssh", 80))
  end)
end)

describe("window title", function()
  local handler
  package.loaded.wezterm.on = function(_, fn)
    handler = fn
  end
  require "events.format-window-title"

  local function title(text)
    local pane = { title = text }
    return handler({ active_pane = pane, tab_index = 0 }, pane, { 1 })
  end

  it("shortens program paths only", function()
    assert.are.equal("fish", title "/bin/fish")
    assert.are.equal("pwsh", title [[C:\Program Files\PowerShell\7\pwsh.exe]])
    assert.are.equal("Fix client/server sync", title "Fix client/server sync")
  end)
end)

describe("leader hints", function()
  local function noop()
    return {}
  end
  package.loaded.wezterm.action = setmetatable({}, {
    __index = function()
      return noop
    end,
  })
  package.loaded.wezterm.action_callback = noop
  package.loaded["lantern.api"] = {
    light = setmetatable({}, {
      __index = function()
        return noop
      end,
    }),
  }
  package.loaded["chord.api"] = {
    command = { clear = noop, register_many = noop, apply = noop },
    overlay = { apply = noop },
    conflicts = noop,
    __entry_lhs = function(entry)
      return #entry.key > 1 and ("<%s>"):format(entry.key) or entry.key
    end,
  }
  package.loaded["warp.api"].ribbon = {
    new = function()
      return {
        text = "",
        append = function(self, _, _, text)
          self.text = self.text .. text
        end,
      }
    end,
  }
  local chord = require "utils.chord"
  chord.apply {
    keys = {
      { key = "w", mods = "LEADER", desc = "window mode" },
      { key = "p", mods = "LEADER", desc = "lantern mode" },
      { key = "o", mods = "LEADER", desc = "harbor picker" },
      { key = "Space", mods = "LEADER", desc = "key search" },
      { key = "x", mods = "CTRL", desc = "not a leader binding" },
    },
  }
  local function hints(width)
    return chord.leader_hint_layout(width, { background = "b", foreground = "f" }, "a").text
  end

  it("fills the width exactly, whatever it is", function()
    for width = 0, 120 do
      assert.are.equal(width, utf8.len(hints(width)), "at width " .. width)
    end
  end)

  it("lists modes, then the other bindings in full when there is room", function()
    assert.are.equal(
      "modes: [w]indow [p] lantern │ o harbor picker / <Space> key search",
      (hints(120):gsub("^ +", ""))
    )
  end)
end)

describe("jetpack bootstrap", function()
  it("clones the release the lockfile records", function()
    local function read(path)
      local f = assert(io.open(path))
      local text = f:read "a"
      f:close()
      return text
    end
    local cloned = read("wezterm.lua"):match '"%-%-branch",%s*"([^"]+)"'
    local locked =
      read("jetpack-lock.json"):match '"sravioli/jetpack%.wz":.-"ref": "([^"]+)"'
    assert.is_truthy(cloned)
    assert.are.equal(locked, cloned)
  end)
end)

describe("Windows shells", function()
  local getenv, open = os.getenv, io.open
  local fs = package.loaded["warp.api"].filesystem
  local is_win = fs.is_win

  after_each(function()
    os.getenv, io.open = getenv, open
    fs.is_win = is_win
    package.loaded["config.general"] = nil
  end)

  ---`config.general` on a Windows where only `files` exist (true: a readable
  ---file; a number: the error code opening it gives).
  local function general(files)
    fs.is_win = true
    os.getenv = function(name)
      return ({
        PATH = [[C:\Windows;"C:\Program Files\PowerShell\7";C:\Users\me\WindowsApps]],
        ProgramFiles = [[C:\Program Files]],
      })[name]
    end
    io.open = function(path)
      local found = files[path]
      if found == true then
        return { close = function() end }
      end
      return nil, "error", found or 2
    end
    local config = require "config.general"
    os.getenv, io.open = getenv, open
    return config
  end

  it("falls back to PowerShell 5 and hides what is not installed", function()
    local config = general {}
    assert.are.equal("powershell.exe", config.default_prog[1])
    assert.are.equal(2, #config.launch_menu)
  end)

  it("finds PowerShell 7 and Git bash", function()
    local config = general {
      [ [[C:\Program Files\PowerShell\7\pwsh.exe]] ] = true,
      [ [[C:\Program Files\Git\bin\bash.exe]] ] = true,
    }
    assert.are.equal("pwsh", config.default_prog[1])
    assert.are.equal(4, #config.launch_menu)
    assert.are.equal([[C:\Program Files\Git\bin\bash.exe]], config.launch_menu[4].args[1])
  end)

  it("finds PowerShell 7 from the Microsoft Store", function()
    local config = general { [ [[C:\Users\me\WindowsApps\pwsh.exe]] ] = 22 }
    assert.are.equal("pwsh", config.default_prog[1])
  end)
end)
