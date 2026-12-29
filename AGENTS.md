# Rules for changes

This file is for anyone changing this repository, people and agents. The
[README](README.md) says what the configuration does and where each kind of change
goes ("Changing things").

## What must stay true

- **Fast.** Only the plugin manager runs before the first screen. Completion, the
  language-server defaults, Mason and the key popup load just after it; every other
  plugin loads on first use. Nothing blocks the editor: no synchronous process call, no lookup of a
  program on the start-up path.
- **Portable.** Plain Lua. No machine-specific path, no hard-coded version. Tools come
  from `$PATH`: the project's toolchain, a devshell or the system's packages. No
  language server, formatter or debugger is installed for the user. Plugins are fetched
  on the first start and syntax parsers on first use.
- **Calm.** No icons or special fonts, no AI features, no format-on-save, no inline
  error text. Colours come from one base16 palette through `lua/czernous/theme.lua`.
- **One place per thing.** Keys only in `lua/czernous/keymaps.lua`; servers, formatters,
  debuggers and test commands in their one table each.

## Before a change is done

1. Run `./tests/check.sh`, then `./tests/check.sh --tripwires`. Read the whole output.
   Report the passed, failed and skipped counts; a skip is a skip, never a pass.
2. A new rule check gets a tripwire: a planted violation that it is seen failing on.
3. A behaviour or a key that changes is changed in the README in the same commit.
4. A claim about speed is measured (`./tests/bench.sh`), with the numbers and the
   machine written where the claim is made.

## Commits

- Under the owner's identity. No tool, model or vendor name as author, co-author or
  credit, in a commit, a branch name or a file.
- Nothing reaches `master` by itself: a branch, the checks, then a merge the owner
  makes or asks for.
- No personal paths, secrets or employer details: the repository is public.
