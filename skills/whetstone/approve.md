# /whetstone approve

Approves commits that are the developer's own work, so they push without blanks. It works on any branch, the default branch included. Run it only when the developer started it.

1. **List the commits** with the Bash tool:

   ```
   sh "${CLAUDE_SKILL_DIR}/scripts/approve.sh" list
   ```

   These are the commits since the branch's last approval that aren't on a remote yet, newest first. If the list is empty, say there is nothing to approve and stop.

2. **Show the list** to the developer as it is (short sha, subject, author, date), and ask them to confirm these commits are their own work, not their AI's. They can confirm all of them, or only up to a given commit (the approval then covers that commit and everything before it). The developer decides which commits are theirs; never decide for them. Stop and wait for their answer.

3. **Record the approval** only after an explicit yes:

   ```
   sh "${CLAUDE_SKILL_DIR}/scripts/approve.sh" record [<sha>]
   ```

   With no sha it approves the branch up to `HEAD`. If the developer declined, record nothing.

4. **Tell the developer** they can push now, and stop; the developer pushes.
