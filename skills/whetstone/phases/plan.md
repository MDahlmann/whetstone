# Phase: plan

Proposes the blanks for this delivery and gets the developer's go-ahead. A blank is built from **body blanks**, which remove the inside of a piece of code and keep its declaration, so the code still compiles. Its shape follows the technique's tier. Read `${CLAUDE_SKILL_DIR}/references/tier-rules.md` section 1 first. (Structural blanks, budgets and ranking come later.)

1. **Pick the candidates.** Work only from the techniques the scan settled, under their ledger names. For each technique whose tier is below T3 (read its file in `<learning>/ledger/techniques/`; provisional tiers count as they are), find one place in the delivery where the technique's learning lies in how the code behaves, and shape the blank by the tier (`tier-rules.md` section 1: T0 test part and core piece, T1 and T2 the core mechanism). The core piece or mechanism is a body blank:
   - one method, constructor, property accessor, or lambda (such as a route handler), whose body shows the technique; the declaration stays;
   - never a test, except the test part of a T0 blank, which `tier-rules.md` defines (a T0 plan says whether the test part is dropped because the original has no tests);
   - only in code the AI's commits wrote, never in code from a commit excluded at the scan as the developer's own work (the cut check in `practice-state.md` refuses it);
   - prefer code that the original's tests exercise, so the check can run them;
   - small enough to write in a few minutes; a body of a few to about 30 lines.

   Propose at most the plan size in `${CLAUDE_SKILL_DIR}/references/settings.md` (3), at most one per technique. If no technique is below T3, or nothing in the delivery fits a body blank, say so and offer the waiver or stopping instead.

2. **Show the plan** in one message: for each blank, its technique and tier, the file and the member's name (for a T0 blank, the core piece and the tests it takes) (the location only, never what the body does or how), and roughly how many minutes it takes. Say that the code keeps compiling with these blanks in. Then ask the developer to:
   - **accept** the plan;
   - **pick** blanks themselves: drop any, or ask for a different place or technique from the scan (still body blanks);
   - **waive** the delivery instead, with a one-line reason;
   - or **stop** for now.

   Stop and wait for their answer. Never cut anything before they accept.

3. **Act on the answer.** Accept or pick: remember the final list, in the order shown (that order gives the blank numbers), and return to `session.md`. Waive or stop: return to `session.md` with that choice.
