# Phase: reveal

Shows the original for each solved blank, and lets the developer choose, per blank, whether their version ships or the original does (ADR-0007). The evidence counts the same either way. Only blanks that are `solved` are revealed.

1. **Reveal each blank** in one message, in number order:
   - the original's code for the blank (from `git show <original>:<file>`) next to theirs;
   - how they differ. If their approach is a working alternative, describe the difference and the trade-offs of each (readability, performance, extensibility, how it fails), so they can keep theirs and still learn the other. Never judge the original's design or correctness (ADR-0005);
   - for a structural blank, the differences in shape: which types, relations and wiring each version has, and the trade-offs. If an earlier design of theirs was not accepted because it changed the outer contract, discuss it here: what it would have changed for the callers and tests, and why the contract held. No adapter is offered or written;
   - for a repair: what was planted (the blank's `bug`), how their fix differs from the original's, and that they have found it;
   - a suggestion: **take the original** where the difference is only cosmetic (names, formatting, ordering, equivalent syntax), so a reviewer isn't shown working code rewritten for no reason; otherwise it's their call, and keeping theirs is fine.

   Then ask, for each blank: **keep mine** or **take the original**. Stop and wait.

2. **Record each choice**: set the blank's `status` to `mine` or `original` in `delivery.json`. Nothing is copied yet; `references/finishing.md` does that when committing. If a file holds several blanks and they chose differently, say that the original's code for the one taken goes back into its place by hand at the commit.

3. Go on to the quiz (`${CLAUDE_SKILL_DIR}/phases/quiz.md`), then return to `session.md`.
