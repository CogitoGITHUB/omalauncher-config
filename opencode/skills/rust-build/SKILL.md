---
name: Rust Build
description: How to build, check and test Rust in the console ecosystem on this phone
---

# Rust builds here

Ecosystem root: `/root/subnet/subnet-engine`. Every path below is relative to it.

## Where the workspaces are

| tree | crate command |
|------|---------------|
| `engine-console/console` | the shell and its TUIs: `cargo build -p console@0.116.2`, `cargo check -p console-screen`, `-p console-settings`, `-p console-entry` |
| `engine-console/editor/editor/editor` | the editor: `cargo check --bin hot-path` |
| `runpm/package-manager` | the package manager: `cargo check`, `cargo build -p subnet-pm` |
| `engine-console/rmp`, `engine-console/finder`, `engine-console/history`, `engine-console/ssh/ssh-manager`, `engine-console/screen/zellij`, `engine-console/server` | each its own workspace |

## Speed and sharing

- Reuse compiled deps: `CARGO_TARGET_DIR=/root/run-cargo-target`.
- Use all cores: `CARGO_BUILD_JOBS=8` (the graph decides how many run at once).
- Cargo takes an exclusive lock on a target dir: a second build waits. Never kill the other build to get the lock.
- This is a phone under proot: a full shell build took 53 minutes. Long builds go to the background, never a wait loop. Do not poll: you are resumed when the build ends.

## Verifying

- `cargo nextest run -p NAME` for tests (parallel, clearer output than `cargo test`).
- `cargo check` for types, `cargo build` for a binary.
- Read the FIRST error batch, fix it, re-run. Fix by implementing, never with `todo!()`.
- `rustfmt --check FILE` (add `--edition 2024` for edition-2024 crates).
- Snapshot tests (`insta`) for rendered frames and parser output, property tests (`proptest`) for parsers: they catch mistakes before a 20-minute rebuild.

## Fast tooling (always use)

- `sccache`: `RUSTC_WRAPPER=sccache` - one shared compile cache across every target dir.
- `mold` (or `lld`): `RUSTFLAGS="-C link-arg=-fuse-ld=mold"` - linking is what takes minutes here.
- `bacon`: watch + check/clippy/test in one TUI while editing.
- `just`: task lines in a `justfile` per tree instead of retyping long commands.
- `cargo-nextest`, `cargo-watch`, `cargo-mutants`, `cargo-llvm-cov`, `cargo-audit`, `cargo-deny`, `cargo-udeps`, `cargo-hack`, `cargo-semver-checks` for the rest.
- Install from pacman or prebuilt release binaries first; compile from source only when there is no package.
- When a long build or push finishes, notify the owner: `omalauncher notify <title> [text]` - one precise message per job, never several at once.

## Pitfalls seen

- `cargo build -p console` is ambiguous with the crates.io `console` crate: use `-p console@0.116.2`.
- With `--manifest-path`, `--bin NAME` resolves against the workspace default package: prefer `-p crate -p crate2`.
- Never edit a script while it runs (bash reads incrementally).
- Native deps need system tools: cmake (rmp's opus), a C/C++ compiler, make, pkg-config.
