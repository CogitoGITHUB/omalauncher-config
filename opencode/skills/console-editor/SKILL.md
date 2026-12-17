---
name: console-editor
description: Use when you need to read a file the way the console editor sees it, search one with the editor's Vim-style pattern language, validate a .run page, or list marks and jumps - from the editor's read-only MCP tools or by running `runtd` on the file.
---

# The console editor

The console editor opens a file, shows it through its own line buffer, and
keeps a journal of every change. Its command is `runtd`.

## Running it

```
runtd FILE          # open FILE in the live editor
runtd mcp           # serve the read-only MCP tools over stdio
```

## Keys in the live editor

| keys | what they do |
|---|---|
| `/` `?` | search forward / backward |
| `n` `N` | next / previous match |
| `*` | search for the word under the cursor |
| `space m` | set a mark under a letter |
| `'` | jump to a mark |
| `C-o` / `C-i` | jump back / forward in the jump list |
| `za` `zc` `zo` | toggle / close / open one fold |
| `zR` `zM` | open / close every fold |
| `Ctrl-G` | toggle indent guides |
| `Ctrl-S` | save |
| `Ctrl-Q` | quit |

## MCP tools

`runtd mcp` speaks JSON-RPC 2.0 on stdin and stdout, one object per line. It
offers only tools that read: none of them writes a file or changes the tree.

| tool | arguments | answer |
|---|---|---|
| `editor_show` | `path` | the file's text through the editor's line buffer |
| `editor_open_info` | `path` | line and byte counts, contract spans, .run parse errors |
| `editor_search` | `path`, `pattern`, `case` (smart/ignore/match), `whole_word` | every match as `line:column: text` |
| `editor_validate` | `path` | every parse error of a .run page, or ok |
| `editor_marks` | `marks`, `jumps` (tab-separated lines) | the marks and the jump list as the editor prints them |

## Examples

Search a page for every heading:

```json
{"jsonrpc":"2.0","id":1,"method":"tools/call","params":{"name":"editor_search","arguments":{"path":"README.run","pattern":"^title"}}}
```

Validate a .run file before editing it:

```json
{"jsonrpc":"2.0","id":2,"method":"tools/call","params":{"name":"editor_validate","arguments":{"path":"widgets/clock.owl"}}}
```
