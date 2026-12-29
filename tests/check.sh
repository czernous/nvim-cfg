#!/usr/bin/env sh
# Headless health check for this Neovim config.
#   ./tests/check.sh                      run all checks (exit code = failures)
#   ./tests/check.sh --tripwires          prove the standards checks can fail: load each
#                                         deliberate violation and insist its check FAILS
#   CHECK_ONLY=<lua pattern> ./tests/check.sh        run only matching checks (no languages)
#   CHECK_JAVA_PROJECT=~/dev/proj ./tests/check.sh   also open a real Java project
#   CHECK_CANARY=1 ./tests/check.sh       inject an error to prove errors are caught
cd "$(dirname "$0")/.." || exit 1

# The checks are of THIS checkout, not of whatever config Neovim would load: a copy
# somewhere else used to be "checked" by loading ~/.config/nvim. Neovim finds a config
# as $XDG_CONFIG_HOME/nvim, so the checkout's folder must have that name.
here=$(pwd -P)
if [ "$(basename "$here")" != nvim ]; then
  echo "check.sh: this checkout is $here; Neovim loads a config only from a folder named nvim. Clone it as .../nvim and run again." >&2
  exit 2
fi
XDG_CONFIG_HOME=$(dirname "$here")
export XDG_CONFIG_HOME

# The checks describe the built-in look: a Stylix palette on this machine (which
# the config would follow) must not change their answers.
export NVIM_BASE16_PALETTE="${NVIM_BASE16_PALETTE-builtin}"
# ...nor must what this user has chosen and remembered (palette, softness), and a run
# must not write into the caches the user's own Neovim reads (the saved theme, compiled
# Lua): the checks get a state folder and a cache folder of their own.
# The data folder is NOT separate: the checks use the plugins, parsers and tools that are
# installed for this user, and install a missing one there, as starting Neovim would.
scratch="$(mktemp -d "${TMPDIR:-/tmp}/nvim-check.XXXXXX")"
XDG_STATE_HOME="$scratch/state" XDG_CACHE_HOME="$scratch/cache"
mkdir -p "$XDG_STATE_HOME" "$XDG_CACHE_HOME"
export XDG_STATE_HOME XDG_CACHE_HOME
trap 'rm -rf "$scratch"' EXIT

if [ "$1" = "--tripwires" ]; then
  failed=0
  for pair in blocking:no_blocking_calls global:no_global_writes reflection:no_reflection \
              deprecated:no_deprecated_api leak:no_buffer_state_leaks \
              whichkey:which_key_groups_used blocking_late:no_blocking_calls \
              blocking_static:no_blocking_calls leak_weak:no_buffer_state_leaks \
              eager:only_theme_loads_at_startup opaque:ui_is_transparent \
              statusline:statusline_is_cheap; do
    wire=${pair%%:*}; target=${pair##*:}
    out=$(CHECK_TRIPWIRE=$wire CHECK_ONLY="^$target\$" nvim --headless --cmd "luafile tests/check.lua" 2>&1)
    # The check must fail BECAUSE of the tripwire: its message has to name the
    # tripwire's own file or table. A check that merely crashed also prints FAIL.
    if printf '%s\n' "$out" | grep "^FAIL $target" | grep -qi "tripwire"; then
      echo "TRIPPED  $wire -> $target fails as it should"
    else
      echo "NOT TRIPPED  $wire -> $target did not fail: this check cannot be trusted"
      failed=$((failed + 1))
    fi
  done
  exit $failed
fi

nvim --headless --cmd "luafile tests/check.lua"
