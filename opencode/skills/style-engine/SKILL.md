---
name: Style Engine
description: Theme roles and how every program reads colours from one style engine
---

# One style engine, every program

## Where it lives

- Themes: `console/styles/NAME.style`; the file `console/styles/active` names the current one.
- Directory resolution: `$CONSOLE_STYLE_DIR`, else the content of `~/.config/run/style-dir`.
- Format: `role = value` lines. Core roles: `text`, `dim`, `error`, `bg`.
  Values: `#rrggbb`, a named colour (`red`, `green`, ...), or `none` (terminal default).
- The engine binary is `console-settings` (Styles tab); `console/style-tool/run-style` is its shim.

## Who reads it

- Many crates carry a near-identical `roles.rs` that resolves the dir: `console/console/src/roles.rs` and its crates (`console-tui`, `console-screen`, `console-command`, ...), the editor (`tui/style/style.rs`), `rmp` (`src/theme.rs`), `brochure`, `finder`, ...
- The editor and the multiplexer poll the file every 150 ms, so a theme change repaints live; most other tools read once at startup.

## Rules

- NEVER add a per-program theme setting or a skin file: one file edit must recolour everything.
- A new role is added to the theme files and to the shared readers, not to one program.
- When a program hardcodes a colour, replace it with the role read.
