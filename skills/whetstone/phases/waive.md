# Phase: waive

A waiver is the developer's deliberate, logged decision to skip practice for a delivery: its commits are approved as they are, with no blanks, and the waiver is recorded alongside bypasses. Only the developer decides to waive; a waiver is never offered as a way past the push lock for the AI.

1. **Ask for a one-line reason**, unless they already gave one. **A waiver needs a reason**: if they give none, or more than one line, ask again, and record nothing until it is a single line. Ask them to describe it in words rather than paste code, since the reason is stored in the learning repo, which syncs online.

2. **Record the waiver and approve the delivery**, only when there is a delivery and the learning repo exists (if it doesn't, tell them to run `/whetstone init`):
   - append one line to `<learning>/waivers-and-bypasses.jsonl`, as `ledger.md` shows: `kind` `waiver`, today's date, the repo's name, the branch, the delivery id, the number of commits in the delivery (all of them, excluded ones included) and the reason (trimmed, quotes escaped);
   - record an appearance for every technique of the scan, as `plan.md` step 7 says, unless already done;
   - approve the branch up to the delivery's last commit:
     ```
     sh "${CLAUDE_SKILL_DIR}/scripts/approve.sh" record <last commit of the delivery>
     ```

3. **Tell the developer** the delivery is waived and they can push now (the push is theirs). Then return to `session.md`.
