# Phase: practice

Opens the practice worktree, cuts the accepted blanks into it, and hands them to the developer with their scenes. Read `${CLAUDE_SKILL_DIR}/references/tier-rules.md` and `${CLAUDE_SKILL_DIR}/references/practice-state.md` first, and the language reference's "Practice" section (for C#, `${CLAUDE_SKILL_DIR}/references/languages/csharp.md`) before step 3.

1. **Open the practice worktree** as `practice-state.md` says ("Opening the practice worktree"): a separate worktree next to the repo, **never under the learning repo**, at a detached HEAD on the original. The main folder stays as it is, so the developer's AI can carry on there. Work only inside the practice worktree from now on; never edit the main folder.
   - If a practice is already open, the session is resuming: the blanks in `delivery.json` are already registered with their numbers; never register them again. Cut an open blank only if its file is still exactly the original's (`practice-state.md`, "Resuming"); one the developer has already filled stays as it is (step 3), register only blanks of the plan that aren't there yet, then go to step 5 and hand over only the blanks still `open`.
   - If the path is in the way, or would be inside the learning repo, relay it and end the session (go to `finish.md` only to sync).

2. **Register each blank**, in the plan's order, as `practice-state.md` says ("Registering a blank"): the next number, status `open`, its `kind` (and `parts`), its scene in the blank's `scene` field. The marker for blank n is `<WORD> <n>`, so the developer can say "blank 2". Say the number and marker.

   **The scene** is a few sentences on what the delivery is for, where this blank fits, what depends on it (its callers, and the tests that exercise it, by name; for a structural blank, only the outer contract, which the marker states too), and what it must achieve: its inputs, outputs and observable behaviour, stated as requirements. It never explains the technique or how to build it: no API names to use, no steps, no pseudo-code, no hints at the original's approach. Don't quote or paraphrase the original's body.

3. **Cut each blank** in the practice worktree with the Edit tool, in the shape of its technique's tier (`tier-rules.md` section 1): replace the body with the blank marker and the smallest placeholder that compiles, exactly as the language reference shows. The declaration stays exactly as it was. Remove the whole body, comments inside it included; leave nothing that hints at the original (no leftover statements, variable names, or comments describing the steps). The one comment allowed is a T1 body blank's stub hint, as `tier-rules.md` defines it (a structural blank leaves only its contract; a test blank only the line naming its code). A T0 blank also cuts the bodies of its test part's tests the same way, each with the blank's marker, and its `tests` list in `delivery.json` names their files. Don't touch any other code, and never touch tests other than a T0 test part or a test blank.

   **A test blank** (`tier-rules.md` section 6) is cut as the language reference's "Cutting test blanks" shows: its tests deleted from `file`, the code under test (`covers`) untouched.

   **A structural blank** (`tier-rules.md` section 5) is cut as the language reference's "Cutting structural blanks" shows: delete the declarations in `file` and in each of its `parts`, and leave the marker (with the contract under it, in `file`) in their place. Write no placeholder and no code of your own. Cut a part's file the same way when the blank was widened to include it.

4. **Check the cut** as `practice-state.md` says ("Checking the cut"), including the build the language reference describes; fix and check again until it passes.

5. **Hand the blanks over** in one message:
   - the **primer** for each blank whose technique is at T0 or T1, as `tier-rules.md` section 2 says (no primer at T2 and above: it is hint rung 1). Primers show no implementation;
   - the practice worktree's path, to open in their editor; they may build and run the tests there as often as they like. At T2 the tests are sealed: they run them but don't open the test files, and the check reports names and pass or fail only;
   - each blank: its number, its file and member, and its scene (a structural blank: its files, and that the **build fails until it is filled**, so the developer fills it before running anything; its tests are sealed when it was widened; a test blank: the code it covers, and that they write the tests for it, which must pass and cover its behaviours);
   - the deal: the original is one `git show` away, and in the main folder, but they agree not to look until their blanks are solved; it is revealed afterwards;
   - to tell you when a blank is done ("blank 1 done"), to ask for a hint on a blank by its number ("hint for blank 1"; any hint makes that blank's evidence aided), or to stop for now (the worktree stays for next time).

   Stop and wait. When they say a blank is done, go to the check (`${CLAUDE_SKILL_DIR}/phases/check.md`). When they ask for a hint, go to `${CLAUDE_SKILL_DIR}/phases/hint.md`. If they ask about a blank, you may restate or clarify its scene, but never explain the technique, show code, or say how the original does it, except as a rung of the hint ladder.
