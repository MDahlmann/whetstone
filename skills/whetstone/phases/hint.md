# Phase: hint

Gives the developer one rung of the hint ladder on a blank, when they ask for it ("hint for blank 2", "I'm stuck on 1"). Enter it from practice step 5 only when they ask; never offer a hint unprompted, and never give more than one rung per request.

1. **Know which blank.** Hints are asked for by blank number. If the request doesn't say which blank and more than one is open, ask which one (`practice.sh list` shows them). Don't guess.

2. **Take the next rung.**

   ```
   sh "${CLAUDE_SKILL_DIR}/scripts/practice.sh" hint <n>
   ```

   It records the rung on the blank and prints which one it is. Give exactly that rung, never a later one, even if the developer asks to skip ahead; they can ask again for the next.
   - Exit `2` with "all three rungs": the ladder is used up. Say so; they can keep trying, or stop for now (the worktree stays). Never go beyond rung 3 by showing more.
   - Exit `2` with "already solved", or no such blank: relay it.

3. **Give the rung**, in a few sentences, about this blank's problem as its scene states it (`practice.sh scene <n>`):
   - **Rung 1, a problem-level nudge**: reframe what the blank must achieve, or point at the part of the problem they may be missing (an input that matters, a case the tests exercise, a property the result must have). No code, no API names, no steps. When the blank's technique is at T2 or above (`ledger.sh show "<name>"`), rung 1 is also where its primer belongs: what the technique is for and why it exists, without how it's built.
   - **Rung 2, a structural nudge**: the shape of a solution in words: the parts it has and how they relate (for example "one pass that accumulates, then a check on the result"). Still no code and no names from the original.
   - **Rung 3, a worked example of a different instance**: a short, complete code example of the same technique applied to a clearly different problem, with different names, types and domain, that they can learn from and then transfer. It must not be the original with things renamed: a different input, output and purpose.

4. **Never reveal the original**, at any rung: don't show, quote or paraphrase its code; don't use its identifiers, literals, helper names or its particular order of steps; don't say "the original does…". If a rung can't be given without giving the original away, give less, and say that the reveal will show it once the blank is solved.

5. **Back to waiting** (practice step 5). The rung counts once given: the blank's evidence will be aided, at the highest rung used, however it's solved. Tell them that once, the first time they ask for a hint on a blank.
