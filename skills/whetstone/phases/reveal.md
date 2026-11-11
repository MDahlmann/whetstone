# Phase: reveal

Shows the original for each solved blank, and lets the developer choose, per blank, whether their version ships or the original does (ADR-0007). The evidence counts the same either way.

1. **Reveal each blank** in one message, in number order:
   - the original's code for the blank (from `git show <original sha>:<file>`) next to theirs;
   - how they differ. If their approach is a working alternative, describe the difference and the trade-offs of each (readability, performance, extensibility, how it fails), so they can keep theirs and still learn the other. Never judge the original's design or correctness (ADR-0005);
   - a suggestion: **take the original** where the difference is only cosmetic (names, formatting, ordering, equivalent syntax), so a reviewer isn't shown working code rewritten for no reason; otherwise it's their call, and keeping theirs is fine.

   Then ask, for each blank: **keep mine** or **take the original**. Stop and wait.

2. **Record each choice**:

   ```
   sh "${CLAUDE_SKILL_DIR}/scripts/practice.sh" choose <n> mine|original
   ```

   For a file whose blanks all take the original, the script restores the whole file when committing. If it says the file holds other blanks they keep, put the original's code back into this blank's place yourself with the Edit tool, exactly as the original has it, and only there.

3. Return to `session.md`.
