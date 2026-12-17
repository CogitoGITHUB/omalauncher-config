---
name: Memory
description: How durable facts are kept across sessions on this machine
---

# Memory

- The memory file is `/root/.config/opencode/memory.md`; it is loaded as an instruction in every session.
- Read it at the start. Append a fact when you learn something durable: a path, a bug cause, a build quirk, a decision.
- Keep it short and factual: one line per fact, grouped by topic. Never log a session, never keep done work.
- Project-specific facts belong in that project's `AGENTS.md`; memory is for what applies across projects on this machine.
- Nested `AGENTS.md` files load automatically as you explore a tree, so put details where they belong instead of all in memory.
