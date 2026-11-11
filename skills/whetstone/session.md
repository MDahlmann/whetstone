# /whetstone: the main session

A whetstone session takes one delivery (the AI's commits since the branch's last approval, or since it split off) through these phases, in order. Read each phase's file when you enter that phase, not before, and follow it.

| phase | file | status |
|---|---|---|
| scan | `${CLAUDE_SKILL_DIR}/phases/scan.md` | built |
| plan | `${CLAUDE_SKILL_DIR}/phases/plan.md` | built (body blanks only) |
| practice | `${CLAUDE_SKILL_DIR}/phases/practice.md` | built |
| hint (during practice, when asked) | `${CLAUDE_SKILL_DIR}/phases/hint.md` | built |
| check | `${CLAUDE_SKILL_DIR}/phases/check.md` | built |
| reveal | `${CLAUDE_SKILL_DIR}/phases/reveal.md` | built |
| quiz | — | not built yet |
| waive (instead of plan to quiz) | `${CLAUDE_SKILL_DIR}/phases/waive.md` | built |
| finish | `${CLAUDE_SKILL_DIR}/phases/finish.md` | built |

## The flow

0. **A practice already open?** Run `sh "${CLAUDE_SKILL_DIR}/scripts/practice.sh" list`. Exit `0` means this branch's delivery is already being practised (it prints each blank's number, status, technique and file): skip the scan and plan, and continue in the practice phase at step 1, which picks up where it stopped. Exit `3` means there is none; go on.
1. **Scan.** Always first.
2. **Plan.** It proposes body blanks; the developer accepts or picks them, or chooses instead to:
   - **waive** the delivery with a one-line reason: its commits are approved as they are and the push goes through, and the waiver is recorded;
   - **stop**: the delivery stays unapproved, so the push lock keeps refusing it until it's practised or waived.
3. **Practice**, then **check** each blank the developer says is done, until all are solved, giving a **hint** rung whenever they ask for one. The developer can stop at any time; the practice worktree stays for the next session.
4. **Reveal**, once every blank is solved.
5. **Waive**, instead of 3 and 4, if they chose it.
6. **Finish.** Always last, even when the developer stopped, so whatever the session recorded is synced.

## References

Load these only when a phase file says so:

- `${CLAUDE_SKILL_DIR}/references/ledger.md`: the ledger's files and schema, and what may never be written into them.
- `${CLAUDE_SKILL_DIR}/references/languages/<language>.md`: language-specific knowledge. Only `csharp.md` exists.

## Rules for the whole session

- Only the developer can start a session. Ask, and wait for their answer, wherever a phase says to ask; never answer for them.
- Nothing code-related ever enters the learning repo (ADR-0004): no code, file paths, class or method names from the delivery. Technique names describe the technique, never this code.
- Whetstone teaches; it does not review (ADR-0005). Never comment on the quality of the AI's original.
- Whetstone never writes, edits or removes tests.
- Never show, quote or paraphrase the original's code for a blank before the reveal.
- Never push the developer's repo with `git push`. The only push is `practice.sh push` in the finish phase, after the developer has said yes.
