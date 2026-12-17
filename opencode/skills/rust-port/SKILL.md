---
name: Rust Port
description: The rules this codebase follows when porting and repairing Racket into Rust
---

# Port rules

- NO placeholders, ever: no `todo!()`, `unimplemented!()`, `panic!("not implemented")`, no "stays in Racket" comment. If the original has a stub, return a real value or a documented error.
- No Racket references in new code, docs or comments.
- One file per agent: read only your file, write the sibling `.rs`, do not wire.
- Hyphenated file names become modules through `#[path]`: `error-type.rs` is `crate::errors::error_type`.
- Each module family has its own `ErrorKind`/`StateError` copy - check what the caller passes before reusing one.
- Mapping when porting:
  - ports -> `std::io` readers/writers, threads -> `std::thread`,
  - boxes/parameters -> plain structs or `Arc<Mutex<_>>`,
  - Racket structs -> Rust structs/enums, subprocess -> `std::process`.
- The `.rkt` originals of ported trees are in git history under the old path: `git show <commit>:<path>.rkt`.
- Verify: `rustfmt --check`, then `cargo check`, fix the first error batch, repeat.
