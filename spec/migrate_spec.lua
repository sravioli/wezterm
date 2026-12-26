-- Spec for .github/scripts/migrate-v6.sh: a throwaway v6 checkout with local
-- edits moves to v7, and nothing the user wrote is lost.

local SETUP = [[
set -eu
script=$PWD/.github/scripts/migrate-v6.sh
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
export GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@t GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@t
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir "$tmp/wezterm" && cd "$tmp/wezterm"
git init -q -b main
mkdir -p utils/class config
echo picker >utils/class/picker.lua
echo original >config/font.lua
git add . && git commit -qm v6
git switch -qc v7
git rm -q utils/class/picker.lua
echo plugins >plugins.lua && echo new >config/font.lua
git add . && git commit -qm v7
git switch -q main
]]

local function run(body)
  local file = os.tmpname()
  local f = assert(io.open(file, "w"))
  f:write(SETUP, body)
  f:close()
  local ok = os.execute(("bash '%s' >/dev/null 2>&1"):format(file))
  os.remove(file)
  return ok == true
end

describe("migrate-v6.sh", function()
  it("keeps edits in the backup and the patch, then moves to v7", function()
    assert.is_true(run [[
echo "my edit" >config/font.lua
echo untracked >notes.txt
echo y | MIGRATE_REF=v7 bash "$script" "$PWD"
test "$(cat config/font.lua)" = new
test -f plugins.lua
test "$(cat notes.txt)" = untracked
test "$(cat ../wezterm.v6-backup/config/font.lua)" = "my edit"
grep -qx "+my edit" overrides/v6-changes.patch
grep -q "my edit" overrides/v6.lua
]])
  end)

  it("discards nothing unless the answer is yes", function()
    assert.is_true(run [[
echo "my edit" >config/font.lua
if echo n | MIGRATE_REF=v7 bash "$script" "$PWD"; then exit 1; fi
test "$(cat config/font.lua)" = "my edit"
test ! -e plugins.lua
]])
  end)

  it("stops before touching an untracked file v7 tracks", function()
    assert.is_true(run [[
echo mine >plugins.lua
if echo y | MIGRATE_REF=v7 bash "$script" "$PWD"; then exit 1; fi
test "$(cat plugins.lua)" = mine
test ! -e ../wezterm.v6-backup
]])
  end)
end)
