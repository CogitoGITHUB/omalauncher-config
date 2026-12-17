---
name: Package Manager Dev
description: The subnet-pm install, dev and live loop, its state dirs and its known issues
---

# subnet-pm

Path: `runpm/package-manager` (crate `subnet-pm`, lib `subnet_pm`).

## Commands

- `subnet-pm apply SPECDIR` - plan only, changes nothing.
- `subnet-pm apply SPECDIR --confirm` - build and install.
- `subnet-pm check DIR`, `plan`, `status`, `update`, `rollback`, `activate`, `hold`, `why`, `owner`, `verify`.
- `install.sh` bootstraps the PM and then applies `runpm/manifests/console.run`.

## State

- Root: `$XDG_DATA_HOME/state` (default `~/.local/share/state`): `store/`, `work/`, `journal/`, `vault/`, `prefix/NAME/current`.
- Journal: `journal/NAME/slot.jsonl`; a step whose input hash already landed is skipped.
- Work dir: `work/NAME` - the exported source; cargo target dirs live inside it.

## Known issues (fix them, do not work around)

- A local source's pin is reused from the vault, so editing the source tree does not change the input hash: the export is skipped and the old work copy is built. Dev mode needs the pin refreshed when the tree changes.
- The lighter plan/check reader (`entry/documents.rs`) has its own parser and Spec type next to the full reader (`spec/spec-read.rs`) - consolidate.
- The dry run and the confirmed apply used different spec readers (fixed: both accept `.run`).
