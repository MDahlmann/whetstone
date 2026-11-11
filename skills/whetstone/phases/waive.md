# Phase: waive

A waiver is the developer's deliberate, logged decision to skip practice for a delivery: its commits are approved as they are, with no blanks, and the waiver is recorded alongside bypasses. Only the developer can waive; never suggest it to get past the push lock for the AI.

1. **Ask for a one-line reason**, unless they already gave one. Ask them to describe it in words, not to paste code; the reason is stored in the learning repo, which syncs online.

2. **Record the waiver and approve the delivery**:

   ```
   sh "${CLAUDE_SKILL_DIR}/scripts/waive.sh" "<reason>"
   ```

   - Exit `0`: the waiver is recorded and the branch is approved up to the delivery's last commit.
   - Exit `2`: the reason was empty or more than one line. Ask again.
   - Exit `3`: there is no delivery to waive. Say so.
   - Exit `4`: there is no learning repo. Tell them to run `/whetstone init`.

3. **Tell the developer** the delivery is waived and they can push now. Don't push for them. Then return to `session.md`.
