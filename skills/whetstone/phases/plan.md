# Phase: plan

Chooses the budget, ranks the candidates, proposes the blanks and gets the developer's go-ahead. A blank is a **body blank**, which removes the inside of a piece of code and keeps its declaration so the code still compiles, or a **structural blank**, which removes declarations too and breaks the build until it is filled, or, for a technique at T3 or above, a **repair**, which plants one bug in the original (`tier-rules.md` section 6). Its shape follows the technique's tier and its kind follows where the technique's learning lies. Read `${CLAUDE_SKILL_DIR}/references/tier-rules.md` sections 1, 5 and 6 and `${CLAUDE_SKILL_DIR}/references/settings.md` first, and `${CLAUDE_SKILL_DIR}/references/ledger.md` ("Record an appearance" and "focus").

1. **Gather what ranking needs.** Work only from the techniques the scan settled, under their ledger names. For each, read its file in `<learning>/ledger/techniques/` (a sub-technique's entry is in its parent's file, `ledger.md`; each entry is ranked, blanked, quizzed and given appearances on its own, and the parent itself is never a candidate while it has sub-techniques; tier; a provisional tier counts as it is; appearances inside the window; `misses`, if any), and read `focus` in `<learning>/repos/<repo name>.json`. If the developer's message names a focus ("focus on X"), record it first (`ledger.md`, limit 3).

2. **Quick pass.** When there is at least one technique, every one is T3 or above, and none is near dulling (`settings.md`: no technique is, until the dulling rules exist), nothing needs practising: do not plan, ask no budget and cut nothing. Say so in one line. Record an appearance for each technique (step 7), set `choice` in `delivery.json` to `quick-pass`, approve the branch up to the delivery's last commit (`sh "${CLAUDE_SKILL_DIR}/scripts/approve.sh" record <last commit of the delivery>`), tell the developer they can push now (don't push for them), and return to `session.md` as if the delivery were waived (go on to the finish phase's sync). A focus technique at T3 or above does not stop a quick pass. Add one line saying they may ask for a repair of one of the techniques instead (only where the original has runnable tests); if they do, go on to step 3 with only that pick. If the language is unsupported or no technique was found, this is not a quick pass: offer the waiver or stopping.

3. **Pick the candidates.** A technique is a candidate when its tier is below T3 or it is near dulling. For each, choose the kind by where its learning lies (`tier-rules.md` section 5), find one place in the delivery for it, and shape the blank by the tier (`tier-rules.md` section 1: T0 test part and core piece, T1 and T2 the core mechanism, T3 and above as T2).
   - **Structural** where the learning lies in the shape of the code and code outside the blank uses its names (section 5 says what the marker may state, when to widen to the callers, and when to fall back to a body blank). Work out the contract and any widening now; the plan names the files, never the contract's content or the design.
   - **Repair** only for a technique that is an earned T3 or above, and only when the developer picked it (they pick in step 6, or ask for it at a quick pass): it needs runnable tests of the original for the member (`tier-rules.md` section 6; the language reference says how to tell). If the tests can't run here, say so and offer a body blank for the technique. Name the member where the bug will be planted; never what the bug is.
   - **Body** otherwise: one method, constructor, property accessor, or lambda (such as a route handler), whose body shows the technique; the declaration stays.

   For every blank:
   - never a test, except the test part of a T0 blank, which `tier-rules.md` defines (a T0 plan says whether the test part is dropped because the original has no tests);
   - only in code the AI's commits wrote, never in code from a commit excluded at the scan as the developer's own work (the cut check in `practice-state.md` refuses it);
   - prefer code that the original's tests exercise, so the check can run them;
   - small enough to write in a few minutes; a body of a few to about 30 lines.

   At most one candidate per technique. If nothing in the delivery fits a blank for any candidate, say so and offer the waiver or stopping instead.

4. **Rank them** by learning payoff, in this order:
   1. **Focus techniques first.** Those named in the repo's `focus`, among themselves by the score below.
   2. **The others by score**: the tier points for the technique's tier (`settings.md`; a near-dulling T3 or above scores 0 here), plus the structural bonus, plus one point per appearance inside the window (at most the counted maximum), plus the miss bonus for each entry in a provisional technique's `misses` (`ledger.md`). Ties go to the lower tier, then to the order the scan listed them.
      - **Structural bonus:** applies when the candidate's blank is structural (`tier-rules.md` section 5).
   3. **A provisional T2 only when no earned T2 competes**: if any candidate (focus or not) is an earned (non-provisional) T2, leave every non-focus provisional T2 out of the proposal; the developer can still pick it.

5. **Suggest the budget** (`settings.md`): the smallest of small, medium, large whose minutes cover the estimated minutes of all the ranked candidates (large if none does). Then **build the proposal** at that budget: go down the ranking and add each candidate whose estimated minutes (by its tier) still fit in what is left of the budget, skipping the ones that don't. If even the top candidate exceeds the budget, propose it alone and say it takes longer.

6. **Show the plan** in one message: the suggested budget with its minutes (and that the developer chooses: small, medium or large, no daily cap), then for each blank, in rank order: its technique and tier, why it ranks (focus, appearances, structural), its kind (body, structural or repair), the file and the member's name (for a T0 blank, the core piece and the tests it takes) (the location only, never what the body does or how), and its estimated minutes against the budget. Say that the code keeps compiling with the body blanks in, and **flag every structural blank as build-breaking** (the build fails until it is filled), naming the files it cuts (widened callers included); say so too when a technique fell back to a body blank for lack of outer tests. Say that a repair needs runnable tests and that one bug is planted in the member, and that T3 and above techniques can be picked for a repair. Mention that a repair solved without hints is the solve T4 needs. Then ask the developer to:
   - **choose the budget** (the suggestion, or another size; a new size means re-proposing the blanks for it);
   - **accept** the plan;
   - **pick** blanks themselves: drop any, or choose any technique from the scan, T3 and above included, or a different place, as long as the picks' estimated minutes add up to at most the budget (the kind is chosen again by `tier-rules.md` section 5). Over the budget: say by how much and ask them to drop one or choose a larger budget; never exceed it;
   - **waive** the delivery instead, with a one-line reason;
   - or **stop** for now.

   Stop and wait for their answer. Never cut anything before they accept.

7. **Act on the answer and record it.** Accept or pick: write `budget` (`small`, `medium` or `large`) and `choice` (`accepted` when the list is the proposal as shown, `picked` when the developer changed it) into `delivery.json` (`practice-state.md`), remember the final list with each blank's kind and, for a structural one, its parts and contract, in the order shown (that order gives the blank numbers) and return to `session.md`. Waive: return to `session.md` with that choice. Stop: record nothing and return.

   **Appearances.** On a quick pass, accept, pick or waive, record an appearance (`ledger.md`) for every technique of the scan that gets no blank in this delivery. (On stop, record none: nothing is decided and the next session scans again.) A technique with a blank in the final list gets none.
