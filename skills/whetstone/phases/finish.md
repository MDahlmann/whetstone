# Phase: finish

Ends every session that got past the scan's first step. Step 1 runs only when the delivery was practised, every blank is chosen at the reveal and the quiz is `done`; with the quiz still open, nothing is committed, approved or pushed. Step 2 always runs. Read `${CLAUDE_SKILL_DIR}/references/finishing.md` before step 1 and `${CLAUDE_SKILL_DIR}/references/ledger.md` ("Syncing") before step 2.

1. **Ship the developer's version** (ADR-0007): their code goes in as its own commit on top of the AI's, then the branch is approved, pushed and the practice worktree removed. Run the git steps from `finishing.md`.

   1. **Propose a commit message** (`finishing.md` §1). If every blank took the original, there is nothing to commit: say so; the original itself is approved and pushed.

   2. **Ask once**: show the message and say what happens on yes: the commit goes on top of the AI's commit on `<branch>`, the branch is approved up to it and pushed to its remote, and the practice worktree is removed. They may edit the message. Stop and wait. **Push nothing without an explicit yes**; if they say no, leave everything as it is and go to step 2.

   3. **Prepare, commit, handle a moved branch, move the branch and approve** (`finishing.md` §2 to §5). If the branch moved while they practised, their commit is rebased onto the new tip and the new commits ship with it. A conflict is walked through with the developer (`finishing.md` §4), never decided for them. If the branch was rewritten, or local changes are in the way, relay it and go to step 2.

   4. **Push** only after the yes in step 1.2 (`finishing.md` §6), and relay a failure.

   5. **Remove the practice worktree** (`finishing.md` §7).

2. **Sync the learning repo**: commit whatever this session recorded in it (ledger entries, aliases, evidence, a waiver) and push it to the developer's private remote, as `ledger.md` ("Syncing") says. The repo name is the repo's folder name and the delivery id is the one from the scan. Relay the outcome in plain words.

3. **Say what happens next** in one line: after a pushed delivery or a waiver, they're done (after a waiver, they can push); if they stopped during practice, the reveal, the quiz or a conflict, the practice worktree stays and `/whetstone` picks it up again where it stopped; if they stopped before practice, the push lock keeps refusing the delivery until they run `/whetstone` again.
