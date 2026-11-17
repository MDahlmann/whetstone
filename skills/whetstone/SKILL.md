---
name: whetstone
description: Whetstone sessions, started only by the developer with /whetstone, /whetstone init, /whetstone approve, /whetstone merge, /whetstone area or /whetstone report.
argument-hint: "[init|approve|merge|area|report]"
disable-model-invocation: true
---

# Whetstone

The developer ran `/whetstone $ARGUMENTS`. Dispatch on the first word, `$0`:

| `$0` | read and follow |
|---|---|
| empty | `${CLAUDE_SKILL_DIR}/session.md`, the main whetstone session |
| `init` | `${CLAUDE_SKILL_DIR}/init.md` |
| `approve` | `${CLAUDE_SKILL_DIR}/approve.md` |
| `merge` | `${CLAUDE_SKILL_DIR}/phases/merge.md`: merge two techniques (the rest of the message names them) |
| `area` | `${CLAUDE_SKILL_DIR}/phases/areas.md`: move a technique to another area, or rename an area (the rest of the message says which) |
| `report` | `${CLAUDE_SKILL_DIR}/phases/show-ledger.md`: show tiers, dulling, appearances, prerequisites, waivers and bypasses, generated fresh and never saved |
| anything else | the developer's message to an open session (for example "hint for blank 1", "blank 2 done", "keep mine"): `${CLAUDE_SKILL_DIR}/session.md`, which reads the saved state and applies the message to it. With no practice open, run the session from the scan and use the message as the developer's answer wherever a phase asks something it answers (the plan, a waiver's reason). If it answers nothing, it is an unknown subcommand: say which subcommands exist (`/whetstone`, `/whetstone init`, `/whetstone approve`, `/whetstone merge`, `/whetstone area`, `/whetstone report`) and stop. |

Rules for every subcommand:

- **Bypass check first.** In a repo with `<common>/whetstone/config`, every subcommand except `init` and an unknown one begins with `${CLAUDE_SKILL_DIR}/phases/bypasses.md` (commits that reached a remote without an approval, recorded once and neutrally) before its own steps.
- Speak in whetstone's domain words, as the phase and reference files define them: delivery, approval, push lock, blank marker, ledger, area, technique, tier, provisional, scan, waiver, blank, body blank, scene, original, practice worktree, practice notes, evidence.
- You work with plain git in the **Bash tool** (not PowerShell). The learning repo's JSON files are written with the Write and Edit tools; the delivery's working state under `.git` with simple Bash calls (`session.md` has the shell rule). If the Bash tool isn't available, say that whetstone needs the Bash tool, and stop. Do not work out a delivery or a ledger match by reading files by hand.
- You run two scripts, in `${CLAUDE_SKILL_DIR}/scripts/`: `init.sh` (init) and `approve.sh` (listing unapproved commits and recording an approval, the one format the pre-push hook also reads). Run them as `sh "<path>" ...`. Everything else is git and the file formats in the references.
- Defaults and thresholds live in `${CLAUDE_SKILL_DIR}/references/settings.md`. Read them there; never use values from memory.
- Tier rules (blank shapes, primers, promotions, settlement) live in `${CLAUDE_SKILL_DIR}/references/tier-rules.md`. Load it before every ledger write and apply tiers from it, never from memory.
- Push only with a plain `git push` in the finish phase, after the developer has said yes to the commit message and the push. Never push earlier, never with `--no-verify` or `--force`, never set `core.hooksPath`, and never edit, delete or work around the pre-push hook.
- Never write into the learning repo by any other route than the formats in `references/ledger.md`, and never into the real `~/learning` when the run points at another learning repo (`references/settings.md` says which one).
