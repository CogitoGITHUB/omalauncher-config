---
name: console-orchestrator
description: Use when several agents work together and their messages, approvals, audit trail, loops or budgets must be tracked - the console-orchestrator CLI and its MCP tools (send, inbox, approval, audit, state) keep that state as plain JSON.
---

# Console orchestrator

Several agents, one shared record: who is registered, what they sent each
other, what waits for a person's approval, what happened, and how many
rounds or money a job may use. Every fact is a JSON record in one store, so
any agent or shell can read it and a restart loses nothing.

State lives in `CONSOLE_ORCHESTRATOR_HOME`, or `~/.local/share/console-orchestrator`
when it is not set. One file per record kind under that folder.

## Commands

```
console-orchestrator agent register w1 --kind worker --session main
console-orchestrator agent list                 the handles
console-orchestrator send w1 w2 hello           one message, answered with its key w1:1
console-orchestrator inbox w2                   what w2 has not read
console-orchestrator ledger waiting w2          the same, as the waiting-for-you queue
console-orchestrator ledger read w1:1           record that it was read
console-orchestrator ledger reply w1:1 got it   answer it as its own fact
console-orchestrator approval request w2 "rm -rf build" --reason stale
console-orchestrator approval allow 1 --by person    or deny 1
console-orchestrator loop start build 5         at most 5 rounds
console-orchestrator loop next build            prints run or stop
console-orchestrator backend define opencode "opencode run" arg
console-orchestrator audit add decision person "allowed 1"
console-orchestrator audit check                intact or broken
console-orchestrator kill set "stop everything" stop every agent at once
console-orchestrator kill clear                 let them run again
console-orchestrator session open main /root/subnet
console-orchestrator tools find NEED   what the machine already has for a need
```

## Always learn, always update

For anything you do, not only browser work:

- Look first: `tools find <need>` lists matching skills, MCP servers,
  plugins, package manager manifests and executables on PATH, and the
  OpenDock directory (over MCP) finds installable ones. Only say there is
  no tool for this after both come back empty.
- Write down what you learn: a durable fact goes where it will be read
  again - the package's AGENTS.md, this skill, or memory - one fact, one
  home, and update the entry when it changes.
- Ask how the next run can do better: what took long, what was
  rediscovered, what was missing. Fix that before moving on.

## MCP tools

When the host starts `console-orchestrator mcp serve` it offers
`orchestrator_send`, `orchestrator_inbox`, `orchestrator_approval`,
`orchestrator_audit` and `orchestrator_state` over standard input and
output, one JSON object per line.

## Rules that matter

- A decision is written once: an approval cannot be flipped after it is
  answered, only asked again as a new request.
- The kill switch is a file, not a record, so it still reads when the
  store is busy or broken; check it before acting.
- The audit chain names the entry before each entry: `audit check` says
  broken when one was removed.
