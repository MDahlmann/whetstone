# Phase: finish

Ends every session that got past the scan's first step. Step 1 runs only when the delivery was practised and every blank is chosen at the reveal; step 2 always runs.

Scripts are in `${CLAUDE_SKILL_DIR}/scripts/`; run them from the repo's main folder with the Bash tool as `sh "<path>" ...`.

1. **Ship the developer's version** (ADR-0007): their code goes in as its own commit on top of the AI's, then the branch is approved, pushed and the practice worktree removed.

   1. **Propose a commit message**: one neutral line, in the repo's usual style, saying what the change does to the code (for example "Validate new books with a local helper"). It never mentions whetstone, practice, blanks, learning or the AI. If every blank took the original, there is nothing to commit: say so; the original itself is approved and pushed.

   2. **Ask once**: show the message and say what happens on yes: the commit goes on top of the AI's commit on `<branch>`, the branch is approved up to it and pushed to its remote, and the practice worktree is removed. They may edit the message. Stop and wait. Push nothing without an explicit yes; if they say no, leave everything as it is and go to step 2.

   3. **Commit and approve**:

      ```
      sh "${CLAUDE_SKILL_DIR}/scripts/practice.sh" commit "<message>"
      ```

      It takes the blank markers out, restores the files where the original was taken, commits in the practice worktree, moves the branch to the new commit (updating the main folder's checkout when the branch is checked out there) and records the approval.
      - Exit `2`: the message mentions whetstone or a marker, a blank isn't solved and chosen, or a marker is still in the code. Fix it and run it again.
      - Exit `6`: the branch moved while they practised (new commits on it). Rebasing isn't built yet: tell them their version is safe in the practice worktree, that nothing was committed, and stop here (go to step 2).
      - Exit `4`: relay the message (for example, local changes in the main folder are in the way) and go to step 2.

   4. **Push**, only after the yes in step 1.2:

      ```
      sh "${CLAUDE_SKILL_DIR}/scripts/practice.sh" push
      ```

      Exit `5`: the push failed; relay the reason. The commit and approval stand, so they can push themselves later. Never push with `git push` yourself, and never with `--no-verify`.

   5. **Remove the practice worktree**:

      ```
      sh "${CLAUDE_SKILL_DIR}/scripts/practice.sh" close
      ```

2. **Sync the learning repo**: commit whatever this session recorded in it (ledger entries, aliases, evidence, a waiver) and push it to the developer's private remote.

   ```
   sh "${CLAUDE_SKILL_DIR}/scripts/sync.sh" "Whetstone session: <repo name> <delivery id>"
   ```

   The repo name is the repo's folder name and the delivery id is the one `delivery.sh show` printed. The message holds nothing else: no code, no technique details.

   - Exit `0`: relay its lines in plain words. If it says there is no remote yet, mention once that the developer can add their own private remote to sync the ledger between machines.
   - Exit `5`: the session is committed locally but the push failed. Relay the reason; it will be pushed after the next session. Don't try to fix the remote yourself.
   - Exit `4`: relay the message.

3. **Say what happens next** in one line: after a pushed delivery or a waiver, they're done (after a waiver, they can push); if they stopped during practice, the practice worktree stays and `/whetstone` picks it up again; if they stopped before practice, the push lock keeps refusing the delivery until they run `/whetstone` again.
