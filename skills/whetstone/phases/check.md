# Phase: check

Decides whether a blank the developer says is done is solved. Whetstone teaches; it does not review: the original is the authority on what the code must do, not the only way to do it. Read the language reference's "Check" section before step 2.

1. **Read their code** for blank `<n>` in the practice worktree (`delivery.json` has its file; the marker is gone because filling a blank replaces it). Read the original's version for yourself with `git show <original>:<file>`.

2. **Run the original's tests** in the practice worktree, as the language reference says. The original's tests are the only tests. Tests that fail only because another blank is still open (its placeholder throws) don't count against this blank.
   - **Another structural blank is still open:** the build fails until it is filled, so nothing can be checked yet. Tell the developer the check waits until that blank (by number) is filled, record nothing, and go back to waiting. Don't judge by reading instead.
   - **For a repair**, report which test still fails and what it observed, and leave out where the bug is.
   - **No runnable tests** cover this blank (there are none, or they can't run here: the SDK is missing, restoring packages fails, they need a database or other service): say so plainly, judge by reading their code alongside the original, and tell the developer the check was made by reading. Evidence from reading counts the same.
   - **A test blank** (`tier-rules.md` section 7) is judged by the developer's own tests, not the original's: run them against the code in the practice worktree, which is the original, and read the original's tests (`git show <original>:<file>`) to list the behaviours they pin.

3. **Judge the essence.** The blank is solved when the tests that exercise it pass and their code does the same thing as the original in essence: the same observable behaviour for the inputs that matter. It doesn't have to match line for line.
   - **A different approach that works is accepted.** Note it for the reveal, where it is shown as an alternative with its trade-offs.
   - Steer them back towards the original's behaviour only if their code is a clear anti-pattern or a security flaw, and say which, in general terms.
   - **A structural blank** (`tier-rules.md` section 5) is judged by the build and the tests together. It is solved when:
     - the whole solution builds;
     - `git diff --name-only <original>` shows no change to any file outside the blank's `file` and `parts` (new files of the developer's are fine);
     - the tests that reach it pass.

     Any design behind the contract is accepted and noted for the reveal. If the developer changed code or tests outside the blank, or the design needs a name or call shape the contract doesn't have, it is **not solved**: say which name or call shape of the contract isn't met, in terms of the contract. Never suggest or write an adapter.
   - **A repair** (`tier-rules.md` section 6) is solved when both hold:
     - the original's tests pass again (run as the language reference says);
     - reading their code against the original (`git diff <original> -- <file>`) shows the blank's `bug` gone in essence.

     Another working fix is accepted and noted for the reveal. Changing a test or a file other than the repair's file is not a fix. If the tests cannot run now (a restore fails, say), judge by reading, which counts the same (step 2).
   - **A test blank** is solved as `tier-rules.md` section 7 says (including the question for an uncovered behaviour, which sets `rung` to at least 1 first and keeps the blank open). Report failing tests by name and what they observed.
   - **Not solved yet:** say what doesn't hold yet, in terms of behaviour (which test fails and what it observed, or which requirement from the scene isn't met), without saying how to fix it or what the original does. Go back to waiting while they try again.

4. **Record the solve**, only when it passed, and only if the blank is still `open` (solving again records nothing):
   - append one evidence item to the blank's technique in the ledger (for a test blank, its testing technique and no other) (`ledger.md`): `kind` `freehand` with `rung` 0 if no hint was given, else `aided` with the blank's `rung` from `delivery.json` (the highest given; you don't pass it, you read it). A repair is `kind` `repair` with the blank's `rung` (0 if none). `repo` and `delivery` are the repo's name and the delivery id. No code, no file path, no names from the delivery in it;
   - apply the tier rules to the technique's file, as `tier-rules.md` section 3 says (load it now; settle a provisional technique, or promote on the stated evidence only), and announce any tier change as a notice with its evidence;
   - set the blank's `status` to `solved` in `delivery.json`, and its heading's `[open]` to `[solved]` in the practice notes (`practice-state.md` "Practice notes"; skip it if the notes are missing).

   Tell them in one line that blank `<n>` is solved and how it was checked (by the tests, or by reading), then the tier notice if there is one. A T0 blank is solved when its core piece and its test part both hold: the tests they wrote pass and pin the behaviour the scene lists (judge by reading, since the original's tests are not theirs). At a blank of T2 or above, tests are reported by name and pass or fail only.

5. **Next.** If blanks are still open, go back to waiting (practice step 5). When every blank is solved, go to the reveal (`${CLAUDE_SKILL_DIR}/phases/reveal.md`).
