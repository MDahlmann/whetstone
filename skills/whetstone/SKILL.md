---
name: whetstone
description: Whetstone sessions, started only by the developer with /whetstone, /whetstone init or /whetstone approve.
argument-hint: "[init|approve]"
disable-model-invocation: true
---

# Whetstone

The developer ran `/whetstone $ARGUMENTS`. Dispatch on the first word, `$0`:

| `$0` | read and follow |
|---|---|
| empty | `${CLAUDE_SKILL_DIR}/session.md`, the main whetstone session |
| `init` | `${CLAUDE_SKILL_DIR}/init.md` |
| `approve` | `${CLAUDE_SKILL_DIR}/approve.md` |
| anything else | say which subcommands exist (`/whetstone`, `/whetstone init`, `/whetstone approve`) and stop. |

Rules for every subcommand:

- Use the domain words from the project's glossary: delivery, approval, push lock, blank marker, ledger, technique, tier, provisional, scan, waiver, blank, body blank, scene, original, practice worktree, evidence.
- Run the scripts with the **Bash tool** (not PowerShell), always as `sh "<path>"` with the path quoted. The scripts live in `${CLAUDE_SKILL_DIR}/scripts/`. If the Bash tool isn't available, say that whetstone needs it to run its scripts, and stop. Never work out by hand what a script would have done.
- Defaults and thresholds live in `${CLAUDE_SKILL_DIR}/scripts/config.sh`. Read them there; never use values from memory.
- Never edit, delete or work around the pre-push hook, and never set `core.hooksPath`.
- Never edit files in the learning repo (`~/learning`) directly; the scripts write them.
