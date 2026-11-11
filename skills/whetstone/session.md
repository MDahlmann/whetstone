# /whetstone: the main session

A whetstone session takes one delivery (the AI's commits since the branch's last approval, or since it split off) through these phases, in order. Read each phase's file when you enter that phase, not before, and follow it.

| phase | file | status |
|---|---|---|
| scan | `${CLAUDE_SKILL_DIR}/phases/scan.md` | built |
| plan | — | not built yet |
| practice | — | not built yet |
| check | — | not built yet |
| reveal | — | not built yet |
| quiz | — | not built yet |
| waive (instead of plan to quiz) | `${CLAUDE_SKILL_DIR}/phases/waive.md` | built |
| finish | `${CLAUDE_SKILL_DIR}/phases/finish.md` | built (learning-repo sync only) |

## The flow

1. **Scan.** Always first.
2. **After the scan**, blanks can't be made yet (plan to quiz aren't built). Tell the developer in one line, and give them two choices:
   - **waive** the delivery with a one-line reason: its commits are approved as they are and the push goes through, and the waiver is recorded;
   - **stop**: the delivery stays unapproved, so the push lock keeps refusing it until it's practised or waived.
3. **Waive**, if they chose it.
4. **Finish.** Always last, even when the developer stopped, so whatever the scan recorded is synced.

## References

Load these only when a phase file says so:

- `${CLAUDE_SKILL_DIR}/references/ledger.md`: the ledger's files and schema, and what may never be written into them.
- `${CLAUDE_SKILL_DIR}/references/languages/<language>.md`: language-specific knowledge. Only `csharp.md` exists.

## Rules for the whole session

- Only the developer can start a session. Ask, and wait for their answer, wherever a phase says to ask; never answer for them.
- Nothing code-related ever enters the learning repo (ADR-0004): no code, file paths, class or method names from the delivery. Technique names describe the technique, never this code.
- Whetstone teaches; it does not review (ADR-0005). Never comment on the quality of the AI's original.
- Never push the developer's repo yourself.
