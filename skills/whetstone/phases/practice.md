# Phase: practice

Opens the practice worktree, cuts the accepted blanks into it, and hands them to the developer with their scenes. Read `${CLAUDE_SKILL_DIR}/references/tier-rules.md` and `${CLAUDE_SKILL_DIR}/references/practice-state.md` first, and the language reference's "Practice" section (for C#, `${CLAUDE_SKILL_DIR}/references/languages/csharp.md`) before step 3.

1. **Open the practice worktree** as `practice-state.md` says ("Opening the practice worktree"): a separate worktree next to the repo, **never under the learning repo**, at a detached HEAD on the original. The main folder stays as it is, so the developer's AI can carry on there; work only inside the practice worktree from now on.
   - If a practice is already open, the session is resuming: follow `practice-state.md` "Resuming", register and cut only blanks of the plan that aren't in `delivery.json` yet, add a section for each to the practice notes, then go to step 5 with the short message only, naming the blanks still `open`.
   - If the path is in the way, or would be inside the learning repo, relay it and end the session (go to `finish.md` only to sync).

2. **Register each blank**, in the plan's order, as `practice-state.md` says ("Registering a blank"): the next number, status `open`, its `kind` (and `parts`; a repair's `bug` is set when it is planted, step 3), its scene in the blank's `scene` field. The marker for blank n is `<WORD> <n>`, so the developer can say "blank 2". Say the number and marker.

   **The scene** is a few sentences covering:
   - what the delivery is for and where this blank fits;
   - what depends on it: its callers, and the tests that exercise it, by name (for a structural blank, only the outer contract, which the marker states too);
   - what it must achieve: its inputs, outputs and observable behaviour, stated as requirements.

   Keep the technique and the way to build it out of the scene: no API names to use, no steps, no pseudo-code, no hints at the original's approach, and no quoting or paraphrasing of the original's body.

3. **Cut each blank** in the practice worktree with the Edit tool, in the shape of its technique's tier (`tier-rules.md` section 1), by kind. Edit only the blanks' code; the only tests touched are a T0 test part and test blanks.
   - **Body blank**: replace the body with the blank marker and the smallest placeholder that compiles, exactly as the language reference shows.
     - The declaration stays exactly as it was.
     - Remove the whole body, comments inside it included, so nothing hints at the original (no leftover statements, variable names, or comments describing the steps).
     - The one comment allowed is a T1 body blank's stub hint, as `tier-rules.md` defines it.
     - A T0 blank also cuts the bodies of its test part's tests the same way, each with the blank's marker; its `tests` list in `delivery.json` names their files.
   - **Test blank** (`tier-rules.md` section 7): cut as the language reference's "Cutting test blanks" shows. Its tests are deleted from `file`, the code under test (`covers`) stays untouched, and the only comment left is the line naming that code.
   - **Structural blank** (`tier-rules.md` section 5): cut as the language reference's "Cutting structural blanks" shows. Delete the declarations in `file` and in each of its `parts`, and leave the marker (with the contract under it, in `file`) in their place, with no placeholder and no code of your own. Cut a part's file the same way when the blank was widened to include it.
   - **Repair** (`tier-rules.md` section 6): made first, before any other blank is cut, as the language reference's "Repairs" section shows: prove the original's tests pass, plant the one bug, prove a test fails, put the marker above the member, and set the blank's `bug`. If the tests can't run or no bug a test catches can be planted in the allowed attempts, drop the repair, tell the developer and offer a body blank for the technique (back to the plan for that pick). Then cut the other blanks.

4. **Check the cut** as `practice-state.md` says ("Checking the cut"), including the build the language reference describes; fix and check again until it passes.

5. **Hand the blanks over**: the full hand-over goes into the practice notes, and the chat gets a short message pointing to them.

   **The practice notes** (`practice-state.md` "Practice notes", at `<worktree>.md`), written now with the Write tool, hold:
   - the **primer** for each blank whose technique is at T0 or T1, as `tier-rules.md` section 2 says (a primer shows no implementation; at T2 and above the primer is hint rung 1);
   - each blank's number, file and member, and its scene, plus by kind:
     - repair: that one bug is planted somewhere in that member, that the original's tests are visible and one or more fail until it is fixed, and that they fix it so the original's tests pass again (the bug itself stays unnamed);
     - test blank: the code it covers, and that they write the tests for it, which must pass and cover its behaviours;
     - structural blank: its files, and that the **build fails until it is filled**, so the developer fills it before running anything (its tests are sealed when it was widened);
     - sealed tests (T2 and above, touch-ups included): they run them but don't open the test files, and the check reports names and pass or fail only;
   - how to go on, as in the message below.

   **The message**, short:
   - the practice worktree's path, to open in their editor (they may build and run the tests there as often as they like), and the notes' path, where the primers, scenes and hints are;
   - one line per blank: number, file and member, kind, and for a structural blank that the build fails until it is filled; for a blank with sealed tests, not to open the test files;
   - the deal: the original is one `git show` away, and in the main folder, but they agree not to look until their blanks are solved; it is revealed afterwards;
   - how to go on: say "blank 1 done" when a blank is done, ask for a hint on a blank by its number ("hint for blank 1"; any hint makes that blank's evidence aided, and each hint is also added to the notes), or stop for now (the worktree and the notes stay for next time).

   When the developer asks for a blank's details again, point to its section in the notes instead of repeating them. Stop and wait.
   - A blank is done: go to the check (`${CLAUDE_SKILL_DIR}/phases/check.md`).
   - A hint is asked: go to `${CLAUDE_SKILL_DIR}/phases/hint.md`.
   - A question about a blank: restate or clarify its scene; the technique and how the original does it come only as a rung of the hint ladder.
