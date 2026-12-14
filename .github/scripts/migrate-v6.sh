#!/usr/bin/env bash
# Move a v6 checkout of this config to v7 without losing your local changes.
#
# v7 keeps local changes out of tracked files, in overrides/*.lua. This script:
#   1. copies the whole config folder next to it, as <folder>.v6-backup;
#   2. saves your changes to tracked files (edits and local commits) as
#      overrides/v6-changes.patch, and writes overrides/v6.lua: an empty
#      override that lists each changed file, where it goes in v7, and the lines
#      you added, to port by hand;
#   3. moves the checkout to v7. When you changed tracked files this discards
#      those changes, so it asks first: the backup and the patch keep them.
# It does not translate your changes: v7's key and option formats differ.
# Untracked files stay where they are; it stops first if v7 tracks a file at
# the same path. v6 never saved picker choices, so there is nothing else to
# carry over.
#
#   git -C ~/.config/wezterm fetch origin
#   bash <(git -C ~/.config/wezterm show origin/main:.github/scripts/migrate-v6.sh)
#
# Argument: the config folder (default $XDG_CONFIG_HOME/wezterm, or
# ~/.config/wezterm). MIGRATE_REF is the v7 commit to move to (default
# origin/main). On Windows, run it from Git Bash.
set -euo pipefail

die() { echo "migrate-v6: $*" >&2; exit 1; }

dir=${1:-${XDG_CONFIG_HOME:-$HOME/.config}/wezterm}
ref=${MIGRATE_REF:-origin/main}
cd "$dir" 2>/dev/null || die "no config folder at $dir"
# The real folder, not a symlink to it (stow, dotfiles): cp -a would copy the
# link, and the "backup" would point at the checkout reset --hard discards.
dir=$(pwd -P)
git rev-parse --is-inside-work-tree >/dev/null 2>&1 || die "$dir is not a git checkout"

if ! git cat-file -e HEAD:utils/class/picker.lua 2>/dev/null; then
  echo "$dir is not on v6 (no utils/class/picker.lua): nothing to migrate."
  exit 0
fi
git cat-file -e "$ref:plugins.lua" 2>/dev/null ||
  die "$ref is not v7 (no plugins.lua); run 'git fetch origin' first"

# Plain git output whatever the user's config: real paths, no external diff
# tool, no colour.
g() { git -c core.quotePath=false "$@"; }

base=$(git merge-base HEAD "$ref")
changed=$(g diff --no-ext-diff --name-only "$base")
commits=$(g rev-list --count "$base..HEAD")

# Untracked files where v7 tracks a file: reset --hard would replace them, and
# merge --ff-only would stop halfway. Stop before touching anything.
clash=""
while IFS= read -r file; do
  if [ -e "$file" ] || [ -L "$file" ]; then
    clash="$clash
  $file"
  fi
done < <(g diff --no-ext-diff --name-only --diff-filter=A HEAD "$ref")
[ -z "$clash" ] || die "v7 tracks files you have untracked; move these aside first:$clash"

for file in overrides/v6.lua overrides/v6-changes.patch; do
  [ ! -e "$file" ] || die "$file exists from an earlier run; move it aside first"
done

backup="$dir.v6-backup"
[ -e "$backup" ] && backup="$dir.v6-backup-$(date +%Y%m%d-%H%M%S)"
cp -a "$dir" "$backup"
echo "Backup: $backup"

if [ -z "$changed" ]; then
  echo "No changes to tracked files."
  git merge --ff-only "$ref"
  echo "Done: now on v7. Start WezTerm: the first launch installs the plugins."
  git symbolic-ref -q HEAD >/dev/null ||
    echo "HEAD is detached: run 'git switch -c v7 --track $ref' so 'git pull' works."
  exit 0
fi

# Where a v6 file's changes go in v7. Most specific first.
target() {
  case "$1" in
    config/gpu.lua | utils/gpu.lua)
      echo "config: set config.webgpu_preferred_adapter, or pick one with <leader>p then g" ;;
    events/update-status.lua | events/format-tab-title.lua | utils/class/layout.lua | config/tab-bar.lua)
      echo "plugins.mosaic: mosaic.wz draws the status and tab bars" ;;
    picker/*) echo "plugins.lantern: lantern.wz runs the pickers" ;;
    mappings/default.lua) echo "mappings.keys, in chord's override format" ;;
    mappings/modes.lua) echo "mappings.key_tables, in chord's override format" ;;
    config/*) echo "config: set the same options on the config table" ;;
    events/*) echo "config: register the handler with wezterm.on" ;;
    utils/*) echo "gone in v7: require the plugin that replaced it (chord, sigil, lantern...)" ;;
    *) echo "config, or opts (see opts/)" ;;
  esac
}

mkdir -p overrides
g diff --no-ext-diff --no-color --binary "$base" >overrides/v6-changes.patch
{
  echo "-- Your v6 changes, listed by migrate-v6.sh. This override is empty: port"
  echo "-- each change into the field named for it, then delete what you ported."
  echo "-- overrides/README.md shows every field; v6-changes.patch has the full diff."
  while IFS= read -r file; do
    echo "--"
    echo "-- $file -> $(target "$file")"
    g diff --no-ext-diff --no-color "$base" -- "$file" | sed -n 's/^+\([^+].*\)$/--   \1/p'
  done <<<"$changed"
  echo
  echo "---@type Override"
  echo "return {}"
} >overrides/v6.lua

echo "Changed tracked files ($commits local commit(s) included):"
echo "  ${changed//$'\n'/$'\n  '}"
echo "Saved: overrides/v6-changes.patch and overrides/v6.lua"
printf 'Discard these changes in the checkout and move it to %s? [y/N] ' "$ref"
read -r answer
case "$answer" in
  y | Y | yes) ;;
  *) echo "Stopped. Nothing moved; the backup and overrides/ files stay."; exit 1 ;;
esac
git reset --hard "$ref"
echo "Done: now on v7. Port overrides/v6.lua, then start WezTerm: the first"
echo "launch installs the plugins."
git symbolic-ref -q HEAD >/dev/null ||
  echo "HEAD is detached: run 'git switch -c v7 --track $ref' so 'git pull' works."
