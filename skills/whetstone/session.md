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

0. **Resume an interrupted session?** Run `sh "${CLAUDE_SKILL_DIR}/scripts/practice.sh" status`. Exit `3` means no practice is open for this branch; go on to the scan. Exit `0` means an earlier session stopped part-way, and the practice worktree is still there: skip the scan and plan, tell the developer in one line where it stopped, and continue from the `Stage:` line it prints. The blanks keep their numbers, statuses and any hint rungs already given (shown as "(hint rung <r> given)"); never register them again or renumber them, and the next hint on a blank is the rung after the one given.
   - `practice`: the practice phase at step 1 (it cuts any blank still missing, then hands over the open ones);
   - `reveal`: the reveal, for the solved blanks not chosen yet;
   - `finish` or `push`: the finish phase at step 1 (`push`: the commit and approval are done, so ask once before pushing, then push and close);
   - `conflict`: the finish phase at step 1.3, where a rebase onto the branch's new commits waits for the developer to resolve the files it lists.
1. **Scan.** Always first, unless step 0 resumed. It also settles which commits are the developer's own work and stay out of the session.
2. **Plan.** It proposes body blanks; the developer accepts or picks them, or chooses instead to:
   - **waive** the delivery with a one-line reason: its commits are approved as they are and the push goes through, and the waiver is recorded;
   - **stop**: the delivery stays unapproved, so the push lock keeps refusing it until it's practised or waived.
3. **Practice**, then **check** each blank the developer says is done, until all are solved, giving a **hint** rung whenever they ask for one. The developer can stop at any time (or the session can be cut off); the practice worktree and its state stay, and the next `/whetstone` resumes at step 0.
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
