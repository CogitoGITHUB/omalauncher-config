# Memory

Durable facts for this machine. Short lines, grouped. Project detail belongs in
that project's AGENTS.md.

## Paths

- Ecosystem root: `/root/subnet/core` (moved from the long `universe/.../linux/core` path; a temporary compat symlink may still sit there).
- Repo: `/root/subnet` (git, origin `https://github.com/CogitoGITHUB/subnet.git`).
- Shared cargo target dir: `/root/run-cargo-target`.
- OpenCode config: `/root/.config/opencode` - `cli.json` for TUI settings, `opencode.json` for server config, `skills/` for skills.
- Console state at runtime: `~/.local/share/state` (prefix, store, work, journal, vault) and `~/.config/run` (style-dir, shell-settings, pm-root).

## Build

- `cargo build -p console` is ambiguous with the crates.io `console` crate: use `-p console@0.116.2`.
- Never edit a script while it runs: bash reads scripts incrementally and the run corrupts.
- rmp's audio needs cmake (`opusic-sys`); `install.sh` now checks cargo, cc, c++, make, cmake, pkg-config, git.
- A debug shell build takes ~53 minutes on this phone; run long builds in the background and never poll them.
- Fast Rust tooling: `sccache` as `RUSTC_WRAPPER`, `mold`/`lld` as the linker, `cargo nextest` for tests, `bacon` for watch loops, `just` for task lines. Always prefer them over plain cargo.
- Never turn on `sccache`/`mold` globally while warm target dirs exist: the wrapper and linker flags are part of cargo's fingerprint, so every cached artifact is invalidated and everything recompiles. Use them for fresh target dirs (new packages) only.
- Install from pacman or prebuilt release binaries first; compile from source only when there is no package.

## Package manager

- The single manifest is `runpm/manifests/console.run`.
- `subnet-pm` lives in `runpm/package-manager`; the install UI is `runpm` (ratatui).
- Known bug: a local source's vault pin is reused, so source edits do not change the input hash and journal steps are skipped (stale work copy). Needs the pin refreshed on tree change.
