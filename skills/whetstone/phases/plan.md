# Phase: plan

Chooses the budget, ranks the candidates, proposes the blanks and gets the developer's go-ahead. A blank is built from **body blanks**, which remove the inside of a piece of code and keep its declaration, so the code still compiles. Its shape follows the technique's tier. Read `${CLAUDE_SKILL_DIR}/references/tier-rules.md` section 1 and `${CLAUDE_SKILL_DIR}/references/settings.md` first, and `${CLAUDE_SKILL_DIR}/references/ledger.md` ("Record an appearance" and "focus"). (Structural blanks come with their own ticket.)

1. **Gather what ranking needs.** Work only from the techniques the scan settled, under their ledger names. For each, read its file in `<learning>/ledger/techniques/` (tier; a provisional tier counts as it is; appearances inside the window; `misses`, if any), and read `focus` in `<learning>/repos/<repo name>.json`. If the developer's message names a focus ("focus on X"), record it first (`ledger.md`, limit 3).

2. **Quick pass.** When there is at least one technique, every one is T3 or above, and none is near dulling (`settings.md`: no technique is, until the dulling rules exist), nothing needs practising: do not plan, ask no budget and cut nothing. Say so in one line. Record an appearance for each technique (step 7), set `choice` in `delivery.json` to `quick-pass`, approve the branch up to the delivery's last commit (`sh "${CLAUDE_SKILL_DIR}/scripts/approve.sh" record <last commit of the delivery>`), tell the developer they can push now (don't push for them), and return to `session.md` as if the delivery were waived (go on to the finish phase's sync). A focus technique at T3 or above does not stop a quick pass. If the language is unsupported or no technique was found, this is not a quick pass: offer the waiver or stopping.

3. **Pick the candidates.** A technique is a candidate when its tier is below T3 or it is near dulling. For each, find one place in the delivery where the technique's learning lies in how the code behaves, and shape the blank by the tier (`tier-rules.md` section 1: T0 test part and core piece, T1 and T2 the core mechanism, T3 and above as T2). The core piece or mechanism is a body blank:
   - one method, constructor, property accessor, or lambda (such as a route handler), whose body shows the technique; the declaration stays;
   - never a test, except the test part of a T0 blank, which `tier-rules.md` defines (a T0 plan says whether the test part is dropped because the original has no tests);
   - only in code the AI's commits wrote, never in code from a commit excluded at the scan as the developer's own work (the cut check in `practice-state.md` refuses it);
   - prefer code that the original's tests exercise, so the check can run them;
   - small enough to write in a few minutes; a body of a few to about 30 lines.

   At most one candidate per technique. If nothing in the delivery fits a body blank for any candidate, say so and offer the waiver or stopping instead.

4. **Rank them** by learning payoff, in this order:
   1. **Focus techniques first.** Those named in the repo's `focus`, among themselves by the score below.
   2. **The others by score**: the tier points for the technique's tier (`settings.md`; a near-dulling T3 or above scores 0 here), plus the structural bonus, plus one point per appearance inside the window (at most the counted maximum), plus the miss bonus for each entry in a provisional technique's `misses` (`ledger.md`). Ties go to the lower tier, then to the order the scan listed them.
      - **Structural bonus (hook for the structural-blanks ticket, #11):** the bonus applies when the candidate's blank is *structural* by the blank kinds that ticket defines. Until it is built every blank is a body blank, so the bonus is 0. Do not invent a kind here.
   3. **A provisional T2 only when no earned T2 competes**: if any candidate (focus or not) is an earned (non-provisional) T2, leave every non-focus provisional T2 out of the proposal; the developer can still pick it.

5. **Suggest the budget** (`settings.md`): the smallest of small, medium, large whose minutes cover the estimated minutes of all the ranked candidates (large if none does). Then **build the proposal** at that budget: go down the ranking and add each candidate whose estimated minutes (by its tier) still fit in what is left of the budget, skipping the ones that don't. If even the top candidate exceeds the budget, propose it alone and say it takes longer.

6. **Show the plan** in one message: the suggested budget with its minutes (and that the developer chooses: small, medium or large, no daily cap), then for each blank, in rank order: its technique and tier, why it ranks (focus, appearances, structural), the file and the member's name (for a T0 blank, the core piece and the tests it takes) (the location only, never what the body does or how), and its estimated minutes against the budget. Say that the code keeps compiling with these blanks in. Then ask the developer to:
   - **choose the budget** (the suggestion, or another size; a new size means re-proposing the blanks for it);
   - **accept** the plan;
   - **pick** blanks themselves: drop any, or choose any technique from the scan, T3 and above included, or a different place, as long as the picks' estimated minutes add up to at most the budget (still body blanks). Over the budget: say by how much and ask them to drop one or choose a larger budget; never exceed it;
   - **waive** the delivery instead, with a one-line reason;
   - or **stop** for now.

   Stop and wait for their answer. Never cut anything before they accept.

7. **Act on the answer and record it.** Accept or pick: write `budget` (`small`, `medium` or `large`) and `choice` (`accepted` when the list is the proposal as shown, `picked` when the developer changed it) into `delivery.json` (`practice-state.md`), remember the final list in the order shown (that order gives the blank numbers) and return to `session.md`. Waive: return to `session.md` with that choice. Stop: record nothing and return.

   **Appearances.** On a quick pass, accept, pick or waive, record an appearance (`ledger.md`) for every technique of the scan that gets no blank in this delivery. (On stop, record none: nothing is decided and the next session scans again.) A technique with a blank in the final list gets none.
