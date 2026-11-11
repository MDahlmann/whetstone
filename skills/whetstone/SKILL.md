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
| `init` | `${CLAUDE_SKILL_DIR}/init.md` |
| `approve` | `${CLAUDE_SKILL_DIR}/approve.md` |
| empty | the main session is not built yet. Say so in one line and stop. |
| anything else | say which subcommands exist (`init`, `approve`) and stop. |

Rules for every subcommand:

- Use the domain words from the project's glossary: delivery, approval, push lock, blank marker, ledger.
- Run the scripts with the **Bash tool** (not PowerShell), always as `sh "<path>"` with the path quoted. The scripts live in `${CLAUDE_SKILL_DIR}/scripts/`.
- Defaults and thresholds live in `${CLAUDE_SKILL_DIR}/scripts/config.sh`. Read them there; never use values from memory.
- Never edit, delete or work around the pre-push hook, and never set `core.hooksPath`.
