# Phase: practice

Opens the practice worktree, cuts the accepted blanks into it, and hands them to the developer with their scenes. Read the language reference's "Practice" section (for C#, `${CLAUDE_SKILL_DIR}/references/languages/csharp.md`) before step 3.

Scripts are in `${CLAUDE_SKILL_DIR}/scripts/`; run them from the repo's main folder with the Bash tool as `sh "<path>" ...`.

1. **Open the practice worktree.**

   ```
   sh "${CLAUDE_SKILL_DIR}/scripts/practice.sh" open
   ```

   It creates a separate worktree next to the repo (never under the learning repo), at a detached HEAD on the branch's tip, and prints its path. The main folder stays as it is, so the developer's AI can carry on there. Work only inside that path from now on; never edit the main folder.
   - Exit `0`. If it says "already open", the session is resuming: run `practice.sh list`. The blanks listed are already registered with their numbers; never register them again. Cut any listed blank whose marker `verify` says is missing (step 3), register only blanks of the plan that aren't listed yet, then go to step 5 and hand over only the blanks still `open`.
   - Exit `3`: there is no delivery. Exit `4`: something is in the way, such as an existing folder at that path. Relay the message and end the session (go to `finish.md` only to sync).

2. **Register each blank**, in the plan's order, with its scene on stdin:

   ```
   sh "${CLAUDE_SKILL_DIR}/scripts/practice.sh" blank "<ledger name>" <file relative to the repo root> <<'SCENE'
   <the scene>
   SCENE
   ```

   It prints the blank's number and its marker, `<WORD> <n>`. The number stays the same for as long as the delivery is open, so the developer can say "blank 2".

   **The scene** is a few sentences on what the delivery is for, where this blank fits, what depends on it (its callers, and the tests that exercise it, by name), and what it must achieve: its inputs, outputs and observable behaviour, stated as requirements. It never explains the technique or how to build it: no API names to use, no steps, no pseudo-code, no hints at the original's approach. Don't quote or paraphrase the original's body.

3. **Cut each blank** in the practice worktree with the Edit tool: replace the body with the blank marker and the smallest placeholder that compiles, exactly as the language reference shows. The declaration stays exactly as it was. Remove the whole body, comments inside it included; leave nothing that hints at the original (no leftover statements, variable names, or comments describing the steps). Don't touch any other code, and never touch tests.

4. **Check the cut.**

   ```
   sh "${CLAUDE_SKILL_DIR}/scripts/practice.sh" verify
   ```

   Exit `1` lists what's wrong (a marker missing or doubled, a file changed that holds no blank, a commit in the worktree, a cut of only code from excluded commits); fix it and verify again. Then build the worktree as the language reference says: body blanks keep the code compiling, so a failed build means the cut is wrong. Fix it until it builds. If the build can't run on this machine (for example, no SDK), say so once and go on.

5. **Hand the blanks over** in one message:
   - the practice worktree's path, to open in their editor; they may build and run the tests there as often as they like;
   - each blank: its number, its file and member, and its scene (`practice.sh scene <n>` prints it);
   - the deal: the original is one `git show` away, and in the main folder, but they agree not to look until their blanks are solved; it is revealed afterwards;
   - to tell you when a blank is done ("blank 1 done"), to ask for a hint on a blank by its number ("hint for blank 1"; any hint makes that blank's evidence aided), or to stop for now (the worktree stays for next time).

   Stop and wait. When they say a blank is done, go to the check (`${CLAUDE_SKILL_DIR}/phases/check.md`). When they ask for a hint, go to `${CLAUDE_SKILL_DIR}/phases/hint.md`. If they ask about a blank, you may restate or clarify its scene, but never explain the technique, show code, or say how the original does it, except as a rung of the hint ladder.
