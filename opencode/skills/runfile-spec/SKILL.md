---
name: Runfile Spec
description: The .run package manifest format and how the package manager reads it
---

# Package manifests are RUN boxes

The one manifest is `runpm/manifests/console.run`.

## Boxes

```
title start / kind: package / NAME / title end
summary start ... summary end
description start ... description end
identity start / version 0.1.0 / license mit / home github.com/USER/REPO / identity end
origin start / local . / origin end          (or `local PATH`, or `git URL COMMIT`)
forge start / stage start / NAME / COMMAND ... / stage end ... / forge end
deliver start / FROM -> TO / tree FROM -> TO ... / deliver end
proof start / CHECK COMMAND / proof end
notes start ... notes end
```

## What the reader does

- In `forge`, a deeper-indented line continues the previous command; a line at the same indent starts a new one.
- `origin local .` means the spec's grandparent directory; `install.sh` rewrites it to the ecosystem root because it copies specs into a flat directory.
- `deliver` is read as words: `FROM -> TO` repeated, `tree` marking a directory.
- The PM converts the boxes to `(spec ...)` text and then reads that (`src/spec/run-file.rs` then `src/spec/spec-read.rs`).
- Install items keep their kind: `bin`, `lib`, `include`, `share`, `man`, `libexec`, `copy-tree`, `symlink`.

## Verify a manifest

- `subnet-pm apply SPECDIR` (no `--confirm`) prints the plan and changes nothing.
- A bad manifest fails at scan, naming the file and the rule.

## Orchestration elements

Four block types describe what an orchestrator runs (`docs/orchestration.md`
in the runfile tree). They are ordinary blocks: same edges, same
`keyword: value` lines.

```
session start / name: work / layout: columns / session end
agent start / name: writer / session: work / state: running / agent end
task start / name: ship the docs / priority: high / depends-on: build, test / task end
state start / of: writer / state: done / state end
```

| block | fields (default) |
| --- | --- |
| `session` | `name` (required), `layout` (`single`: single columns rows grid), `cwd` (`.`), `keep` (`no`) |
| `agent` | `name` (required), `kind` (`opencode`), `command`, `session` (its own name), `pane` (`main`), `workdir` (`.`), `model`, `state` (`idle`: idle running waiting done failed) |
| `task` | `name` (required), `assignee`, `priority` (`normal`: low normal high urgent), `state` (`open`: open active blocked done), `note`, `depends-on` (comma separated) |
| `state` | `of` (required), `state` (required: an agent state, a task state or `paused`), `since`, `note`, `pane`, `session` |

A field written twice, an unknown field and an empty value are refused;
`tags` and `todo` pass anywhere. In one file agent, task and session names
are unique, every `depends-on` names a task, and dependencies have no cycle.

## runfile mcp

`runfile mcp` speaks the Model Context Protocol over stdio (JSON-RPC 2.0,
one object per line) for an editor or AI host. Its tools:

- `runfile_parse` `{path? text?}` - element kinds, names and lines
- `runfile_validate` `{path}` - every error, or `ok`
- `runfile_query` `{path, kind?, name?}` - matching elements with fields
- `orchestration_read` `{dir}` - agents, tasks, sessions, states from `agents.run`, `tasks.run`, `sessions.run`
- `orchestration_state` `{path, of, state, note?}` - replace or append one state block
- `orchestration_render` `{dir}` - the current orchestration as boxed .run text
