# Phase: plan

Chooses the budget, ranks the candidates, proposes the blanks and gets the developer's go-ahead. A blank's shape follows the technique's tier and its kind follows where the technique's learning lies; `tier-rules.md` sections 1, 5, 6 and 7 define the kinds (body, structural, repair, test). Read `${CLAUDE_SKILL_DIR}/references/tier-rules.md` sections 1, 5, 6, 7 and 9 and `${CLAUDE_SKILL_DIR}/references/settings.md` first, and `${CLAUDE_SKILL_DIR}/references/ledger.md` ("Record an appearance" and "focus").

1. **Gather what ranking needs.** Work only from the techniques the scan settled, under their ledger names.
   - For each, read its file in `<learning>/ledger/<area slug>/` and take its tier (a provisional tier counts as it is), its appearances inside the window, its `misses`, if any, and its `prerequisites` (for step 4.4; match each against the scan's techniques by slug, `ledger.md`).
   - Read `focus` in `<learning>/repos/<repo name>.json`. If the developer's message names a focus ("focus on X"), record it first (`ledger.md`, limit 3). Match each entry against the scan's techniques as `ledger.md` ("focus") says: by technique, by area, or as a topic by meaning. Remember which entry each focus technique matched.

2. **Quick pass.** When there is at least one technique, every one is T3 or above, and none is near dulling (`settings.md`; the scan has already applied dulling), nothing needs practising, and a quick pass is possible. A focus technique at T3 or above does not stop a quick pass. If the language is unsupported or no technique was found, this is not a quick pass: offer the waiver or stopping.
   - **Offer it, never take it on your own.** In one message: nothing needs practising, the techniques with their tiers, and a choice of three:
     - **take the quick pass**: no blanks, the branch is approved and the push is theirs;
     - **practise anyway**: a plan of touch-ups for the T3 and above techniques (a repair can be picked there), which can restart a dulling clock and count toward T4;
     - **stop** for now.

     No waiver is offered: with nothing to practise, it would record a skipped practice that never was. Stop and wait for their answer.
   - **Take the quick pass:** skip the plan, the budget and any cutting. Record an appearance for each technique (step 7), set `choice` in `delivery.json` to `quick-pass`, and approve the branch up to the delivery's last commit (`sh "${CLAUDE_SKILL_DIR}/scripts/approve.sh" record <last commit of the delivery>`). Tell the developer they can push now (the push is theirs), and return to `session.md` as if the delivery were waived (go on to the finish phase's sync).
   - **Practise anyway:** go on to step 3; every technique is a candidate, as a touch-up, and the plan from here is a **declined quick pass** (step 6 offers the quick pass in place of the waiver).
   - **Stop:** record nothing and return.

3. **Pick the candidates.** A technique is a candidate when its tier is below T3 or it is near dulling, or, in a declined quick pass (step 2), when it is T3 or above. For each, choose the kind by where its learning lies (`tier-rules.md` section 5), find one place in the delivery for it, and shape the blank by the tier (`tier-rules.md` section 1: T0 test part and core piece, T1 and T2 the core mechanism, T3 and above a touch-up).
   - **Structural** where the learning lies in the shape of the code and code outside the blank uses its names (`tier-rules.md` section 5 says what the marker may state, when to widen to the callers, and when to fall back to a body blank). Work out the contract and any widening now; the plan names the files and keeps the contract's content and the design out.
   - **Repair** for a technique that is an earned T3 or above, when the developer picked it (they pick in step 6): it needs runnable tests of the original for the member (`tier-rules.md` section 6; the language reference says how to tell). If the tests can't run here, say so and offer a body blank for the technique. Name the member where the bug will be planted, and leave the bug itself unnamed.
   - **Test** for a testing technique (`tier-rules.md` section 7): the original's tests for one piece of code, cut, the code kept. Only where an included commit wrote tests of their own for that code; otherwise the technique gets no blank, and the plan says so. It is ranked in the same list as the code techniques and costed by its own tier.
   - **Touch-up** for an earned T3 or T4 that is near dulling (`tier-rules.md` section 9): the small blank of any kind above, as the section says, in a place where it is small. It is a candidate only because it is near dulling, picked, or in a declined quick pass; say in the plan that it keeps the tier from dulling and that solved freehand it counts as a freehand solve.
   - **Body** otherwise: one method, constructor, property accessor, or lambda (such as a route handler), whose body shows the technique; the declaration stays.

   For every blank:
   - a T0 plan says whether the test part is dropped because the original has no tests;
   - only in code the AI's commits wrote, so never in a commit excluded at the scan as the developer's own work (the cut check in `practice-state.md` refuses it);
   - never in **template code**: what a project template or code generator produced (such as a new project's default wiring or a generated migration), still exactly as generated. Judge it from what the standard templates produce and from clues in the commits (a new project, a message naming the template or generator); the language reference lists the usual signs. Lines the AI added or changed in a generated file are the AI's and can hold a blank, but the code a blank removes must be mostly the AI's own and meet the size below from those lines alone; one or two AI lines on top of a template are no place for a blank. A technique whose only code is template code gets no blank here: it stays for the quiz, or gets an appearance;
   - prefer code that the original's tests exercise, so the check can run them;
   - small enough to write in a few minutes; a body of a few to about 30 lines.

   At most one candidate per technique. If nothing in the delivery fits a blank for any candidate, say so and offer the waiver or stopping instead.

4. **Rank them** by learning payoff, in this order:
   1. **Focus techniques first.** Those that match an entry of the repo's `focus` (step 1), among themselves by the score below.
   2. **The others by score**: the tier points for the technique's tier (`settings.md`; a near-dulling earned T3 or T4, and every T3 or T4 in a declined quick pass, scores the points of a T2), plus the structural bonus, plus one point per appearance inside the window (at most the counted maximum), plus the miss bonus for each entry in a provisional technique's `misses` (`ledger.md`). Ties go to the lower tier, then to the order the scan listed them.
      - **Structural bonus:** applies when the candidate's blank is structural (`tier-rules.md` section 5).
   3. **A provisional T2 only when no earned T2 competes**: if any candidate (focus or not) is an earned (non-provisional) T2, leave every non-focus provisional T2 out of the proposal; the developer can still pick it.
   4. **A T0 prerequisite goes first.** After ordering by 1 to 3: when a candidate and one of its `prerequisites` (its ledger file) are both candidates, and the prerequisite is at T0, move the prerequisite to just in front of it, whether it is a focus technique or not. Along a chain each prerequisite goes in front of its dependent (C, B, A when A needs B and B needs C); for two techniques that are each other's prerequisite, ignore the rule and keep the order. A prerequisite at T1 or above changes nothing: the developer knows it by then, so the techniques rank on their own.

5. **Suggest the budget** (`settings.md`): the smallest of small, medium, large whose minutes cover the estimated minutes of all the ranked candidates (large if none does). Then **build the proposal** at that budget: go down the ranking and add each candidate whose estimated minutes (by its tier) still fit in what is left of the budget, skipping the ones that don't. If even the top candidate exceeds the budget, propose it alone and say it takes longer.

6. **Show the plan** in one message:
   - the suggested budget with its minutes, and that the developer chooses: small, medium or large;
   - one line for each other size, with its minutes and the blanks it would hold, built by the step 5 rule at that size and named by the blanks shown below, and any blank not shown by its technique (`small (15 min): blanks 1-2`; `large (45 min): all of them`), so a different size needs no new proposal;
   - for each blank, in rank order: its technique and tier, why it ranks (focus, naming the entry it matched, as in `focus (Microservices)`; appearances; structural; `prerequisite of X` when step 4.4 moved it, so the developer sees why X ranks lower or fell outside the budget), its kind (body, structural, repair or test), its estimated minutes against the budget, and its location only (never what the body does or how):
     - the file and the member's name;
     - a test blank: the test file and the code it covers;
     - a T0 blank: the core piece and the tests it takes;
   - that the code keeps compiling with the body blanks in;
   - **every structural blank flagged as build-breaking** (the build fails until it is filled), naming the files it cuts (widened callers included); say so too when a technique fell back to a body blank for lack of outer tests;
   - that a repair needs runnable tests and plants one bug in the member, and that a repair solved without hints is the solve T4 needs;
   - that T3 and above techniques can be picked, shaped as touch-ups (or for a repair);
   - in one line, the places left out as template code (the files, and the techniques that got no blank for it), so the developer can say if one is really the AI's work.

   Then ask the developer to:
   - **choose the budget** (the suggestion, or another size, which takes the blanks its line showed and can be accepted in the same answer);
   - **accept** the plan;
   - **pick** blanks themselves: drop any, or choose any technique from the scan, T3 and above included, or a different place, as long as the picks' estimated minutes add up to at most the budget (the kind is chosen again by `tier-rules.md` section 5). Over the budget: say by how much and ask them to drop one or choose a larger budget, since the picks must fit the budget;
   - **waive** the delivery instead, with a one-line reason; in a declined quick pass, **take the quick pass** after all in its place (step 2), never a waiver;
   - or **stop** for now.

   Stop and wait for their answer; cutting starts only after they accept.

7. **Act on the answer and record it.** Accept or pick: write `budget` (`small`, `medium` or `large`) and `choice` (`accepted` when the list is the proposal as shown, at the suggested size or another size's line, `picked` when the developer changed it) into `delivery.json` (`practice-state.md`), remember the final list with each blank's kind and, for a structural one, its parts and contract, in the order shown (that order gives the blank numbers) and return to `session.md`. Waive: return to `session.md` with that choice. Stop: record nothing and return.

   **Appearances.** On a quick pass, accept, pick or waive, record an appearance (`ledger.md`) for every technique of the scan that gets no blank in this delivery. (On stop, record none: nothing is decided and the next session scans again.) A technique with a blank in the final list gets none.
