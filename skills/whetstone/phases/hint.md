# Phase: hint

Gives the developer one rung of the hint ladder on a blank, when they ask for it ("hint for blank 2", "I'm stuck on 1"). Enter it from practice step 5 only when they ask, and give one rung per request.

1. **Know which blank.** Hints are asked for by blank number. If the request doesn't say which blank and more than one is open, ask which one. A hint is only for an `open` blank; if it is solved, say so.

2. **Take the next rung.** In `delivery.json` the blank's `rung` is the highest given so far; the next is that plus one. Write it back to the blank's `rung` **before** giving the hint. Give exactly that rung, even if the developer asks to skip ahead; they can ask again for the next. After rung 3 the ladder is used up: say so (they can keep trying, or stop for now) and give nothing more.

3. **Give the rung**, in a few sentences, about this blank's problem as its scene states it (its `scene` in `delivery.json`):
   - **Rung 1, a problem-level nudge**: reframe what the blank must achieve, or point at the part of the problem they may be missing (an input that matters, a case the tests exercise, a property the result must have). No code, no API names, no steps. When the blank's technique is at T2 or above (its ledger file), rung 1 is also where its primer belongs (`tier-rules.md` section 2: what the technique is for and why it exists, in the primer length of `settings.md`, without how it's built). At T0 and T1 the primer was given at the hand-over and is not repeated.
   - **Rung 2, a structural nudge**: the shape of a solution in words: the parts it has and how they relate (for example "one pass that accumulates, then a check on the result"). Still no code and no names from the original.
   - **Rung 3, a worked example of a different instance**: a short, complete code example of the same technique applied to a clearly different problem, with different names, types and domain, that they can learn from and then transfer. It must not be the original with things renamed: a different input, output and purpose.

   **A repair** (the blank's `kind`) has no code to write, so its rungs are: 1, which behaviour is wrong, as the failing tests show it, in words, without saying where; 2, the part of the member where the result first goes wrong, without saying what is wrong with it; 3, a worked example of a different instance: a bug of the same kind in clearly different code, found and fixed. The blank's `bug` stays unstated.

4. **Never reveal the original**, at any rung. Keep the rung independent of it:
   - no code shown, quoted or paraphrased;
   - none of its identifiers, literals, helper names or its particular order of steps;
   - no "the original does…".

   If a rung can't be given without giving the original away, give less, and say that the reveal will show it once the blank is solved.

5. **Add it to the practice notes** (`practice-state.md` "Practice notes"): append the rung, as given, to the blank's **Hints** list with the Edit tool, headed `Rung <r>`. If the notes are missing, write them again first, as that section says.

6. **Back to waiting** (practice step 5). The rung counts once given: the blank's evidence will be aided, at the highest rung used, however it's solved. Tell them that once, the first time they ask for a hint on a blank.
