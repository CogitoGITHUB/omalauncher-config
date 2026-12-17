---
name: rmp
description: Use when working with rmp, the detachable terminal music player on this machine - reading what plays, searching the library, inspecting or editing the queue, driving the TUI, or connecting an agent host to the read-only MCP tools of `rmp mcp`.
---

# rmp, the terminal music player

rmp is a persistent playback server with detachable terminal clients. The
server owns state and the SQLite library; the CLI and TUI talk to it over a
Unix socket. Closing the TUI (or detaching tmux) keeps the music playing.

- If no server runs, read-only commands fail with `server_unavailable`; they
  never start one. Playback and library mutations start one.
- Prefer the CLI over driving the TUI. Every command accepts `--json`, before
  or after the command.
- There is no listening-history command or MCP tool.

## CLI

Read-only (never start a server):

```sh
rmp status --json                      # full state: queue, current, volume, revisions
rmp now --json                         # current track, position, remaining, settings
rmp queue list [--offset N] [--limit N] --json
rmp library list [--offset N] [--limit N] [--kind audio|video|radio] --json
rmp library search [QUERY] [--title T] [--artist A] [--album AL] [--exact] \
  [--exclude TEXT] [--kind audio|video|radio] [--offset N] [--limit N] --json
rmp library track ID --json
rmp library roots --json
rmp volume --json                      # read; `rmp volume 40` sets
rmp sleep status --json
rmp cast status --json
rmp tmux status [--max-width N] [--show-artist]
rmp server status --json
rmp doctor --json                      # paths, server health, terminal, output device
rmp watch --json                       # NDJSON state/progress events until Ctrl+C
```

Playback and queue:

```sh
rmp play [PATH...]                     # resume, or append paths and play the first
rmp play --track ID                    # play a library track, reusing a queue entry
rmp play --queue-item ID               # play an existing queue entry
rmp play --no-queue --track ID         # play outside the queue
rmp pause | resume | toggle
rmp stop [--after-current]
rmp next | prev
rmp seek SECONDS | +SECONDS | -SECONDS
rmp volume 0..100
rmp shuffle on|off
rmp repeat off|one|all
rmp queue add --tracks ID... [--after-current] [--request-id R]
rmp queue add PATH... | --track ID
rmp queue edit --file FILE [--dry-run] [--if-queue-revision N] [--request-id R]
rmp queue remove ID | move ID INDEX | clear
```

Library and server:

```sh
rmp library add PATH|URL [--wait]      # register a folder or import a file/URL
rmp library scan [--wait] [--timeout 60s]
rmp library remove PATH               # unregister, never deletes music
rmp library trash ID | delete ID
rmp library export FILE | import FILE [--dry-run]
rmp library stream add URL --name NAME
rmp server start [--headless|--cast|--cast-http ADDR|--api ADDR]
rmp server stop
```

Exit status is 0 on success, 1 on a connection or operation failure, 2 on
invalid arguments. A timeout during a mutation has an unknown outcome: inspect
state before retrying.

## MCP server

`rmp mcp` speaks MCP over stdio (JSON-RPC 2.0: `initialize`,
`notifications/initialized`, `ping`, `tools/list`, `tools/call`, `shutdown`).
All tools are read-only; results are text content with the CLI's JSON, and
failures set `isError`.

| Tool | Arguments |
| --- | --- |
| `rmp_status` | none |
| `rmp_now_playing` | none |
| `rmp_queue` | `offset`, `limit` |
| `rmp_library_search` | `query`, `title`, `artist`, `album`, `exclude`, `exact`, `kind`, `offset`, `limit` |
| `rmp_library_list` | `kind`, `offset`, `limit` |
| `rmp_library_track` | `id` (required) |
| `rmp_sleep_status` | none |
| `rmp_cast_status` | none |
| `rmp_doctor` | none |

`kind` is `audio`, `video`, or `radio`; `limit` is 1-1000 (default 200);
`exact` needs at least one of `title`, `artist`, `album`.

## TUI keys

`q`, `Esc`, `Ctrl+C` detach (music keeps playing). `Space` play/pause.
`n`/`>` next, `b`/`<` previous, `←`/`→` seek 10s, `+`/`-` volume 5%.
`s` shuffle, `r` repeat off/all/one. `Tab` or `Ctrl-W w` switch library/queue.
`j`/`k` or arrows move, `PageDown`/`PageUp` move ten, `gg`/`G` first/last,
`zz` jump to now playing. `/` search or filter, `f` cycle kind filter.
`Enter` play, `Ctrl+Enter` play without queueing, `e` append, `A` queue the
whole view, `x`/`d` remove or delete with confirmation, `X` clear queue,
`J`/`K` move a queue entry, `v` spectrum, `V` next spectrum style, `:` plugin
commands, `?` key reference.

## Examples

Find a track and line it up next without interrupting playback:

```sh
rmp library search --artist "DAY6" --title "HAPPY" --exact --json
rmp queue add --tracks TRACK_ID --after-current --request-id agent-1 --json
```

Validate a batch edit before applying it:

```sh
rmp now --json
rmp queue edit --file edits.json --dry-run --json
```
