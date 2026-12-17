---
name: subnet-pm
description: Use when you need to inspect package-manager state with subnet-pm - what a profile has installed, what a specs directory would install, why a package is declared, which package owns a path, what is held or outdated, or whether a package still matches its pin - either from the command line or from the read-only MCP tools of `subnet-pm mcp`.
---

# subnet-pm

`subnet-pm` is the package manager for the console/RUN ecosystem. This
skill covers reading its state; anything that changes state (apply with
`--confirm`, fetch, activate, remove, rollback, hold) is a human decision
and is not exposed over MCP.

## When to use it

- Before changing a manifest or lockfile: see the plan and what is pinned.
- When a path is claimed twice: ask who owns it.
- When a package is unexpectedly present or missing: ask why it is declared.
- When an update is proposed: see what is held and what is outdated.
- When a package looks broken: verify it against its pin.

## Command line

Every command takes `--format sexp|json` (default `sexp`); JSON is the
stable shape for a program.

Read-only commands:

```
subnet-pm check DIR              validate every spec file in a directory
subnet-pm plan SPECDIR           show the install plan
subnet-pm lock LOCKFILE          show what the lockfile pins
subnet-pm apply SPECDIR          show the apply plan; changes nothing
subnet-pm apply SPECDIR --lock LOCK   the same dry plan against a lockfile
subnet-pm why LOCK MANIFEST PKG   why a package is declared
subnet-pm owner PROFILE REL      who claims a relative installed path
subnet-pm verify VAULT LOCK PKG  re-check a package against its pin
subnet-pm status PROFILE LOCK    what is installed, with held marks
subnet-pm held PROFILE           what is held
subnet-pm outdated VAULT LOCK PROFILE   what is behind, from the vault
subnet-pm update VAULT LOCK PROFILE     check every locked package
```

State-changing commands (not over MCP): `fetch MANIFEST`,
`apply SPECDIR --confirm`, `activate PROFILE SPECS STATE`,
`remove PROFILE PKG SPECS STATE`, `rollback PROFILE N`,
`hold PROFILE PKG SLOT`.

## MCP server

`subnet-pm mcp` speaks MCP over stdio: JSON-RPC 2.0, one object per line.
It supports `initialize`, `ping`, `tools/list`, `tools/call` and
`shutdown`; notifications get no reply. Every tool is read-only and
returns the same JSON document as the CLI's `--format json`.

| Tool | Arguments | Reads |
| --- | --- | --- |
| `pm_status` | `profile`, `lockfile` | what a profile has installed |
| `pm_plan` | `specs` | the install plan for a specs dir |
| `pm_lock` | `lockfile` | what a lockfile pins |
| `pm_check` | `dir` | validate every spec file |
| `pm_apply_dry` | `specs`, optional `lock` | the apply plan; changes nothing |
| `pm_why` | `lockfile`, `manifest`, `name` | why a package is declared |
| `pm_owner` | `profile`, `rel` | who claims a relative path |
| `pm_verify` | `vault`, `lockfile`, `name` | re-check against the pin |
| `pm_held` | `profile` | what is held |
| `pm_outdated` | `vault`, `lockfile`, `profile` | what is behind |

## Examples

CLI, the dry plan as JSON:

```
subnet-pm plan ./specs --format json
```

MCP, asking why a package is declared:

```
{"jsonrpc":"2.0","id":1,"method":"tools/call",
 "params":{"name":"pm_why",
           "arguments":{"lockfile":"./lock",
                        "manifest":"./console.run",
                        "name":"console"}}}
```
