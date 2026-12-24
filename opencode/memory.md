# Memory

Durable facts for this machine. Short lines, grouped. Project detail belongs in
that project's AGENTS.md.

## Paths

- Ecosystem root: `/root/subnet/subnet-engine` (moved from the long `universe/.../linux/core` path; a temporary compat symlink may still sit there).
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
- Long jobs (builds, pushes): tell the owner when one finishes with `omalauncher notify <title> [text]` - one precise, clear notification per finished job, never several at once.

## Agent tooling

- Node v26 at /root/.local/share/mise/installs/node/lts; no Bun.
- opencode v2.5.1 from mise; config in /root/.config/opencode (opencode.json plugins + mcp, AGENTS.md rules).
- Installed plugins: dcp (compress), envsitter-guard, cc-safety-net, dir-tree-tui, skills-tui, update-notifier, agent-memory, handoff, simple-memory, deja (+ `deja` binary in /root/.local/bin), operator-memory, chisle, opencode-review (vendor/), snippets, opendock (plugin market, bare/pinned 0.1.1; its GUI part is legacy-unsupported on Desktop, server/TUI fine); lemma MCP (29 memory tools), OpenDock MCP (remote, read-only plugin search, tested 2026-12-21 alongside the plugin).
- deja indexes past sessions of every agent on this machine; `deja_recall` before plans, `deja_blame` before editing, `deja_fix` after unfamiliar errors.
- Reuse subagent sessions (`subagent` with a sessionID) instead of spawning new ones.
- /root/.config is its own git repo (omalauncher-config): commit and push config changes there.

## Package manager

- The single manifest is `runpm/manifests/console.run`.
- `runpm` is the one PM binary: the ratatui UI plus the engine linked in from `runpm/package-manager` (one workspace, one package, one install; the old separate `subnet-pm` package is gone).
- Local source pins are content hashes of the tree: `store/local-source-pin.rs` must emit a 40-hex git id, because `Source::new` silently drops anything else (`is_git_id`). A 16-hex hash left the spec Local with an empty pin, so every apply skipped as unchanged (fixed 2026-12-21 with `hex40`).
