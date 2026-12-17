---
name: Console Map
description: Where every package, binary and manifest lives in the console ecosystem
---

# The console ecosystem

Root `/root/subnet/core`: `console/` holds the stack, `runpm/` the package manager.

## Packages to binaries

| package | path | binary |
|---------|------|--------|
| console (shell) | `console/console` | `console` |
| console-screen | `console/console/crates/console-screen` | `console-screen` (shell TUI) |
| console-settings | `console/console/crates/console-settings` | `console-settings` (styles + settings TUI) |
| console-entry | `console/console/crates/console-entry` | `console-entry` (umbrella dispatcher) |
| editor | `console/editor/editor/editor` | `hot-path` (also `face`, `widgets`) |
| console-server | `console/server` | `console-server` |
| runfile | `console/runfile` | `runfile` |
| finder | `console/finder` | `finder` |
| rmp | `console/rmp` | `rmp` (music player) |
| profiles | `console/hats` | `profiles` |
| shell-history | `console/history/crates/shell-history` | `shell-history` |
| ssh-manager | `console/ssh/ssh-manager` | `ssh-manager` |
| orbit | `console/orbit` | `orbit` |
| git-tui | `console/git/git-tui` | `git-tui` |
| git-secrets | `console/git/git-secrets` | `aiusec` delivered as `bin/git-secrets` |
| tree-file-manager | `console/tree-file-manager` | `tree-file-manager` |
| directory-jump | `console/directory-jump` | `directory-jump` |
| prompt | `console/prompt` | `prompt` |
| brochure | `console/brochure` | `brochure` |
| web-interface | `console/web-interface` | `bridge.wasm` |
| zellij | `console/screen/zellij` | `zellij` |
| subnet-pm | `runpm/package-manager` | `subnet-pm` |
| runpm UI | `runpm` | `runpm` (install TUI) |

## Not packages

- `console/style-tool/run-style` and `console/styles/*.style`: the style engine (the shim runs `console-settings`).
- `console/entry/settings/`: `settings-pane.sh` and `settings-catalog.toml` (33 config surfaces, 247 entries).
- `console/screen/multiplexer/`: the old Racket multiplexer, interface reference only.
- `console/console` also has ~50 library crates (console-cli, console-parser, console-tui, ...).

## Install

- One manifest: `runpm/manifests/console.run`.
- `install.sh` bootstraps `subnet-pm`, applies that manifest, adds PATH and the bash start block.
