# Phase: reveal

Shows the original for each solved blank, and lets the developer choose, per blank, whether their version ships or the original does. The evidence counts the same either way. Only blanks that are `solved` are revealed.

1. **Open the diffs.** The code goes to the developer's editor, not the chat. For each solved blank, in number order, and each of its files (`file`, a structural blank's `parts`, a T0 blank's `tests`; a file shared by several blanks once):
   - Copy the original's version beside the worktree, keeping its path so the editor knows the language: `<worktree>.reveal/<file>`, written with `git -C "<worktree>" show <original>:<file>` redirected into it (create the folder first). Always a copy, never the main folder's file: the diff view is editable, and the main folder stays untouched.
   - Run the `diff=` command of `<common>/whetstone/config` (`settings.md`) with the copy, then the developer's file: `<command> "<worktree>.reveal/<file>" "<worktree>/<file>"`, with the Bash tool in the background (`run_in_background`), so a command that waits for its window to close doesn't hold the session.
   - **No editor** (no `diff=` line, `none`, or the command fails): put both versions in the blank's Reveal section of the practice notes instead, as two code blocks, the original's and theirs, of the blank's code only (not a unified diff: with a different approach it reads as one wall of removals and one of additions). Say once that `/whetstone init` can set an editor.
   - A structural blank's new files (the developer's, with no original) open on their own, and the notes name them.

2. **Write the reveal into the practice notes** (`practice-state.md` "Practice notes"): a **Reveal** section under each solved blank's section, with the Edit tool, holding:
   - which diffs were opened (or the two code blocks, with no editor);
   - how they differ. If their approach is a working alternative, describe the difference and the trade-offs of each (readability, performance, extensibility, how it fails), so they can keep theirs and still learn the other. Describe, and leave the original's design and correctness unjudged;
   - for a structural blank, the differences in shape: which types, relations and wiring each version has, and the trade-offs. If an earlier design of theirs was not accepted because it changed the outer contract, discuss it here: what it would have changed for the callers and tests, and why the contract held (no adapter is offered or written);
   - for a repair: what was planted (the blank's `bug`), how their fix differs from the original's, and that they have found it;
   - a suggestion: **take the original** where the difference is only cosmetic (names, formatting, ordering, equivalent syntax), so a reviewer isn't shown working code rewritten for no reason; otherwise it's their call, and keeping theirs is fine.

3. **Tell the developer** in one short message: the diffs are open in their editor (or in the notes), and the notes' Reveal sections hold the comparison. Then, per blank, one or two lines on the main difference and the suggestion, and ask: **keep mine** or **take the original**. No code in the chat. Stop and wait.

4. **Record each choice**: set the blank's `status` to `mine` or `original` in `delivery.json`. Nothing is copied yet; `references/finishing.md` does that when committing. If a file holds several blanks and they chose differently, say that the original's code for the one taken goes back into its place by hand at the commit.

5. Go on to the quiz (`${CLAUDE_SKILL_DIR}/phases/quiz.md`), then return to `session.md`.
