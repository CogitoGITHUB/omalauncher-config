---
name: Console Map
description: Where every package, binary and manifest lives in the console ecosystem
---

# The console ecosystem

Root `/root/subnet/subnet-engine`: `engine-console/` holds the stack, `runpm/` the package manager.

## Packages to binaries

| package | path | binary |
|---------|------|--------|
| console (shell) | `engine-console/console` | `console` |
| console-screen | `engine-console/console/crates/console-screen` | `console-screen` (shell TUI) |
| console-settings | `engine-console/console/crates/console-settings` | `console-settings` (styles + settings TUI) |
| console-entry | `engine-console/console/crates/console-entry` | `console-entry` (umbrella dispatcher) |
| editor | `engine-console/editor/editor/editor` | `hot-path` (also `face`, `widgets`) |
| console-server | `engine-console/server` | `console-server` |
| runfile | `engine-console/runfile` | `runfile` |
| finder | `engine-console/finder` | `finder` |
| rmp | `engine-console/rmp` | `rmp` (music player) |
| profiles | `engine-console/hats` | `profiles` |
| shell-history | `engine-console/history/crates/shell-history` | `shell-history` |
| ssh-manager | `engine-console/ssh/ssh-manager` | `ssh-manager` |
| orbit | `engine-console/orbit` | `orbit` |
| git-tui | `engine-console/git/git-tui` | `git-tui` |
| git-secrets | `engine-console/git/git-secrets` | `aiusec` delivered as `bin/git-secrets` |
| tree-file-manager | `engine-console/tree-file-manager` | `tree-file-manager` |
| directory-jump | `engine-console/directory-jump` | `directory-jump` |
| prompt | `engine-console/prompt` | `prompt` |
| brochure | `engine-console/brochure` | `brochure` |
| web-interface | `engine-console/web-interface` | `bridge.wasm` |
| zellij | `engine-console/screen/zellij` | `zellij` |
| subnet-pm | `runpm/package-manager` | `subnet-pm` |
| runpm UI | `runpm` | `runpm` (install TUI) |

## Not packages

- `engine-console/style-tool/run-style` and `engine-console/styles/*.style`: the style engine (the shim runs `console-settings`).
- `engine-console/entry/settings/`: `settings-pane.sh` and `settings-catalog.toml` (33 config surfaces, 247 entries).
- `engine-console/screen/multiplexer/`: the old Racket multiplexer, interface reference only.
- `engine-console/console` also has ~50 library crates (console-cli, console-parser, console-tui, ...).

## Install

- One manifest: `runpm/manifests/console.run`.
- `install.sh` bootstraps `subnet-pm`, applies that manifest, adds PATH and the bash start block.
