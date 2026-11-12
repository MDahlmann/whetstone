# Reference: the tier rules

Load this file every time you write a technique's ledger file (a new technique, evidence, a tier change) and whenever a phase needs a blank's shape or a primer. Never apply the tier rules from memory. The numbers (sizes, lengths, rungs) are in `settings.md`; only the rules are here. Later tiers and rules add sections to this file.

A technique's tier is read from its ledger file (a sub-technique's, from its entry in the parent's file; section 8); a provisional tier counts as its rating until it is settled. Only the rules below change a tier, and only on evidence from a passed check.

## 1. Blank shapes follow the tier

A blank's shape is the tier its technique has when the plan is made.

| tier | the blank | support |
|---|---|---|
| T0 | the **test part** (the core tests) and the **core piece** (one small core member) | primer |
| T1 | the **core mechanism**: the body of the member where the technique does its work | primer, tests visible, one stub hint |
| T2 | the same scope as T1 | tests sealed, no stub hint; the primer is hint rung 1 |

T3 and above are never proposed by the ranking unless the technique is near dulling (`settings.md`), but the developer may pick one (`phases/plan.md`). Such a blank, proposed or picked, is a **touch-up** (section 9): the T2 support (tests sealed, no stub hint, the primer as hint rung 1), a smaller scope and any kind of blank; section 3 gives it no tier change (except T3 to T4). A **repair** is a different kind of blank (section 6).

- **Test part (T0).** The number of core tests is in `settings.md`. Pick tests of the original that exercise the core piece's behaviour; the developer writes them back. Cut each as a body blank (`phases/practice.md` step 3) in the test file, as parts of the same blank as the core piece. **If the original has no tests for the code, drop the test part**: the T0 blank is the core piece alone, and the plan says so.
- **Core piece (T0).** The smallest member whose body shows the technique's point, cut as a body blank.
- **Core mechanism (T1, T2).** One body blank, picked as the plan phase says. Nothing else is cut.
- **Stub hint (T1).** The placeholder holds one extra comment line under the marker: in plain words, a short question the body starts from (for example "what makes an input acceptable here?"), not a step of the solution and not a list of the original's conditions, fields or values. No identifiers, types or API names, nothing from the original, no code. It is the only comment a cut leaves.
- **Tests visible (T0, T1).** The scene names the tests and the developer may read them.
- **Tests sealed (T2).** The developer may run the tests, but the scene names them only, the check reports each test's name and pass or fail and nothing more, and neither you nor the scene say what a test sets up or asserts. Tell the developer at the hand-over not to open the test files.

## 2. Primers

A primer is a short explanation of what the technique is for and why it exists, in the length `settings.md` gives (the same for a technique and a sub-technique). It never shows how the technique is built: no code, no pseudo-code, no steps, no API calls to make, and nothing from the original. It may lean on a C# or .NET analogy where one helps.

- **T0 and T1:** give the primer at the hand-over, before the first blank. One per technique.
- **T2 and above:** no primer at the hand-over. The same explanation is hint rung 1 (`phases/hint.md`).

## 3. On a passed check

Applied to the practised entry only (a sub-technique is its own entry, section 8), once per blank, when the check records its evidence (`phases/check.md` step 4), after the evidence item is appended. Take the technique's tier and provisional flag from its file as they are before this check.

**3a. Provisional technique: the first blank settles it (ADR-0006).** Set `provisional` to `false` and the tier by the blank's evidence item:

| the evidence item | the tier becomes |
|---|---|
| freehand (`rung` 0) | T3 |
| aided, `rung` in the confirm range of `settings.md` (1 to 2) | T2, confirmed |
| aided, `rung` 3 | T1, corrected |

This applies whatever the self-rating was, and it replaces 3b for this check.

**3b. Earned tier.** Exactly one step, never two for one check:

| now at | evidence | the tier becomes |
|---|---|---|
| T0 | any passed check | T1 |
| T1 | any passed check, hints allowed (the T0 half was owned to get to T1, or claimed by a T1 rating; with this T1 mechanism, both halves are owned) | T2 |
| T2 | a freehand solve (`kind` `freehand`) | T3 |
| T2 | an aided solve | no change |
| T3 | a freehand solve (`kind` `freehand`, or `repair` with `rung` 0) that, counted with the technique's other evidence, makes the T4 count below | T4 |
| T3 | any other solve (aided, or a freehand one that does not make the T4 count) | no change |
| T4 | no rule here yet | no change |

**The T4 count (`settings.md`).** Look at the technique's own evidence list, the new item included. A freehand item is `kind` `freehand`, or `kind` `repair` with `rung` 0. Count the distinct `delivery` values of the freehand items (two items of one delivery count once; the solve that earned T3 counts like any other). The count makes T4 when it reaches the number `settings.md` gives **and** at least one of those items is a repair (`kind` `repair`, `rung` 0). Three freehand solves with no repair among them leave the technique at T3; the next freehand repair then makes T4.

A tier never changes on anything else: not on a waiver, not on a hint, not on a failed check, not on an unsolved blank.

**3c. Write and announce.** Write the new `tier` and `provisional` into the technique's file with the Edit tool (the evidence stays as appended). Then tell the developer in the session, once, a notice that states the change and the evidence it rests on, in this form:

`Tier: <technique> T2 -> T3 (freehand solve of blank 1, no hint)`

For a settlement, say it is settled and by what: `Tier: <technique> provisional T1 -> confirmed T2 (first blank solved with hint rung 2)`. Say it even when the tier stays the same (a confirmed T2). When 3a and 3b change nothing, say nothing about tiers.

## 4. On a quiz answer

Applied by `phases/quiz.md` step 4, once per quizzed technique. **A quiz never changes a tier** (ADR-0006): only a solved blank does (section 3).

- **Passed question:** append the evidence item (`ledger.md`, kind `quiz`). No tier changes and no tier notice, whatever the technique's tier. It never settles a provisional technique, and it does not restart the dulling clock (only a solve does, section 9).
- **Missed question:** no tier changes, ever, and no evidence item. If the technique is provisional, one entry is added to its `misses` (`ledger.md`), which raises its priority for a blank (the miss bonus in the rank score, `phases/plan.md` step 4).

## 5. Structural blanks

A blank has one of two kinds (a repair, section 6, and a test blank, section 7, are others). A **body blank** (section 1) removes the inside of a member and keeps its declaration, so the code compiles. A **structural blank** removes declarations too (types, members, the registration that wires them) and so **breaks the build until it is filled**. It stands in for the core piece (T0) or the core mechanism (T1, T2); a T0 test part stays a body blank.

**Which kind (the plan's choice, per technique).** By where the technique's learning lies:
- in how a member behaves (an algorithm, a check, a query): body blank;
- in the shape of the code (which types exist, how they relate and are wired: an abstraction and its implementation, a generic base, composition, a registration): structural blank.

A structural blank needs code outside the blank that stays and already uses the blank's names (a caller, a DI registration, a test), so the developer's design has something to meet. If there is none, use a body blank.

**The contract.** The marker names only what the code outside the blank already uses: the names, and the call shapes (member names and the argument and return types as the callers use them, how startup or DI code refers to it). It never states the interfaces the removed types implement or extend, their generic parameters, members that no outside code calls, or how the work is split between types. Names and call shapes, not a design.

**When the contract gives the technique away** (for example the outside registration names an interface and its implementation, which already is the pattern):
1. **Widen the blank** to include those callers: the registration or caller code that shows the shape is cut too (each such file is a part of the blank), so the contract shrinks to what is left outside.
2. Only tests that go through an outer boundary (an HTTP call, a public entry point; not the removed types themselves) check it, and they are **sealed** as at T2 (section 1), whatever the tier.
3. **With no such tests, use a body blank** for this technique instead, and say so in the plan.

**The cut.** Whetstone deletes declarations and writes the marker with the contract under it; it never writes code of its own: no placeholder, stub, interface, adapter or glue, in the blank or anywhere else. A structural blank has no stub hint at any tier: the contract is the only comment it leaves. The plan flags every structural blank as breaking the build, and the hand-over says the build fails until it is filled.

**Checking and alternatives.** A structural blank is solved when the whole solution builds with the code outside the blank unchanged and the tests that reach it pass. Any design behind the contract is accepted (shown at the reveal as an alternative). A design that changes the contract (it needs a change to the outside code or a test, renames a name the outside code uses, or changes a call shape) is not accepted as the solution: the check says which name or call shape is not met, and the blank stays open. **No adapter is ever written** to make such a design fit, by whetstone or at its suggestion. The reveal discusses that design and what it would change for the callers.

## 6. Repairs

A **repair** is a blank where whetstone plants one plausible bug in the original instead of removing code. The developer finds and fixes it until the original's tests pass again. It is the only blank whose evidence has `kind` `repair`, and the repair is the solve that T4 needs among its three (section 3b).

**Offered when** both hold; otherwise it is neither proposed nor accepted as a pick (say why, and offer a body or structural blank for the technique):
- the technique is an earned (not provisional) T3 or above (`settings.md`). T3 and above are never ranked in, so a repair comes from the developer's pick (`phases/plan.md`);
- the original has **runnable tests** that exercise the member: a test project covers it and the language reference's conditions for running tests hold on this machine. Check this at the plan; the cut proves it (the language reference says how).

**The planted bug.** The number of bugs `settings.md` gives: one edit inside one member of code an included commit wrote (never a test, never a second place), shaped like a mistake a developer might really make: an off-by-one or inclusive/exclusive bound, an inverted or dropped condition, a wrong operator, swapped arguments, a missing `await` or null check, a wrong default. It must compile, carry no comment or naming that gives it away, and make at least one test of the original fail. A bug no test catches is not planted. Whetstone changes nothing else in the file.

**The marker and the record.** The marker `<WORD> <n>` goes on its own line directly above the member's declaration and nothing else is added: it shows where to look, not what is wrong. The blank's `bug` field in `delivery.json` holds one plain line saying what was changed ("the upper bound of the year check was made exclusive"), for the reveal. The scene says what the member must achieve and which tests exercise it, never what is wrong.

**Support.** No primer and no stub hint. The tests are visible and may be run as often as the developer likes; they are how the repair is checked. Hints: `phases/hint.md`.

**Solved** when the original's tests pass again with the developer's code (or, if they cannot run at the check, reading shows the same) and the planted bug is gone in essence (`phases/check.md`). The evidence item has `kind` `repair` and `rung` the highest hint rung used (0 if none); only `rung` 0 counts as freehand (section 3b).

**The bug never ships.** The planted bug exists only in the practice worktree, uncommitted. A repair is never committed open: at the reveal it ends as `mine` (their fix) or `original`, and `references/finishing.md` section 2 re-runs the tests before a `mine` repair is committed.

## 7. Test blanks

A **test blank** removes the original's tests for one piece of code and keeps the code. It is a blank of its own `kind` (`test`), and it belongs to a **testing technique** (a technique that names how the tests are written, such as "Unit testing with xUnit"), never to the technique the tested code shows. It is the only blank, besides a T0 test part, that cuts tests.

- **Offered only where the original has tests of its own** for that code, written by an included commit of the delivery. No tests, no test blank: whetstone never invents tests or requirements (a testing technique with no such tests gets no blank in this delivery, and the plan says so). It gets no structural bonus.
- **Scope, at every tier:** the original's test members for one piece of code (a class, an endpoint group, a feature), the number in `settings.md` (test blank: tests cut). The code under test, the test class's fields, constructor, helpers and fixtures stay. The tier changes only the support: a primer at T0 and T1 (section 2), none at T2 and above (it is hint rung 1); no stub hint; no sealing (the code under test is open to read; the original tests are gone from the file and are revealed afterwards).
- **The cut** deletes the whole test members, not just their bodies (names and signatures would give the cases away), and leaves the marker with one comment line naming the code under test as the test project refers to it. The build still passes.
- **The scene** says what the code under test is for, where it lives and what it must do for its callers, as requirements. It never lists the original's cases, inputs or assertions.
- **Solved** when the developer's tests pass against the original code and cover the same behaviours as the original's tests in essence: every behaviour the original's tests pin has a test of theirs that would fail if it broke (judged by reading both; a test with no real assertion covers nothing). Different names, structure and extra cases are fine.
- **A missing case is a question.** For a behaviour of the original's tests that theirs doesn't cover, ask about the code's behaviour ("what should happen when X?"), in terms of the code, never naming the original's test, input or assertion and never saying what to assert. Asking counts as a hint: set the blank's `rung` to at least 1 before asking (it goes no higher), so the evidence is aided. The blank stays open until the cases are covered.
- **Evidence** from a test blank is appended to the blank's testing technique and to no other: the tested code's technique gets no evidence, tier change or miss from it. Section 3 then applies to the testing technique as for any blank.

## 8. Sub-techniques and merging

**Sub-techniques** (`ledger.md` "Sub-techniques") follow every rule above as entries of their own: the same ladder, the same blank shapes and the same full-length primer at T0 and T1 (section 2), the same settlement, and the T4 count over the entry's own evidence. A blank, a primer, a quiz question, evidence or an appearance belongs to the one entry it was about; evidence for one sub-technique never counts for a sibling or for the parent. A new sub-technique starts at the parent's tier, then moves alone; it keeps the parent's provisional flag, so a provisional parent's claim is settled by the sub-technique's first blank. The tier of a technique with sub-techniques is the lowest among them, computed on reading, never stored. The ranking and the quiz treat each sub-technique as a technique.

**Merging two entries.** The merged entry's tier comes from the combined evidence; the higher tier is kept only where the evidence supports it. Let `H` be the higher and `L` the lower of the two entries' tiers.
1. **Supported tier `S`:** start at T0 and replay the combined evidence (`ledger.md` "Merging two entries" step 1, in that order) one item at a time, treating each as a passed check of the entry: section 3 (3b) for items of kind `aided`, `freehand` and `repair` (the T4 count looks at the items replayed so far), and ignoring every item of kind `quiz` (a quiz never raises a tier, section 4). Ignore every claim: no provisional rule applies in the replay.
2. **Result `R` = the higher of `L` and the lower of `H` and `S`.** So a tier is never lowered below the lower entry's, and the higher entry's tier above that is kept only when the evidence reaches it.
3. **`provisional`:** `true` when `R` is above `S` (then `R` is `L`, a self-rating the evidence has not confirmed), else `false`.
4. Say what happened in one notice: `Merged: <absorbed> into <survivor>, now T3 (evidence: 1 freehand, 2 aided)`; when `H` was not kept, add `, T4 not kept: the evidence supports T3`. The merge changes nothing else, and it is not a tier change from a check: no evidence is created.

## 9. Dulling and touch-ups

**The clock.** An entry's dulling clock starts at the latest date among its `evidence` items of kind `freehand`, `aided` or `repair` (a solve), its `dulled` date (`ledger.md`) and its `claimed` date. Only a solve restarts it: a solved blank of any kind (freehand or hinted), a solved touch-up or a solved repair. Quiz items, appearances, waivers and bypasses do not. Each entry has its own clock (a sub-technique is its own entry, section 8; the parent shows the lowest tier, so it dulls with them).

**Dulling.** An entry **dulls** by one tier when its clock has run for the days `settings.md` gives for its tier (dulling: T2, T3, T4):
- **T0 and T1 never dull**, provisional or not.
- **Provisional T2:** it dulls to provisional T1 once the days in `settings.md` have passed since `claimed`, whatever evidence it has (a quiz item never settles it, section 4). It stays provisional with `claimed` unchanged; provisional T1 never dulls.
- **Earned T2, T3, T4:** one tier down (T4 to T3, T3 to T2, T2 to T1), `provisional` unchanged.

**When it is applied.** Before any phase uses a tier from a technique's file, starting with the scan's matching (`phases/scan.md` step 4), for every entry the delivery involves. Today comes from `settings.md`. Loop on the entry: while it is due (`today` minus the clock start is at least its tier's days), drop one tier and set `dulled` to the **due date** (clock start plus those days), not today; the next tier's clock then starts there, so a long absence cascades one tier at a time (an example with the days of `settings.md` as they stand: T4 whose last solve is 90 days old: T3 on day 60, T2 on day 81, and stops there, since T2's days run to day 95). Write the new `tier` and `dulled` with the Edit tool and announce each step as its own notice, once:

`Dulled: <technique> T3 -> T2 (no solve since 2026-10-01, 21 days)` (an example: the days are the ones `settings.md` gives for the tier)

A provisional one: `Dulled: <technique> provisional T2 -> provisional T1 (unconfirmed 14 days after the claim on 2026-10-01)` (also an example; see `settings.md` for the days). Dulling is never evidence and never creates an item. A bypass or waiver changes nothing here.

**Near dulling** (the definition is in `settings.md`) is computed on reading from the clock, never stored.

**Touch-ups.** A **touch-up** is the blank for an earned T3 or T4 entry (section 1):
- **When.** Offered by the plan only for a technique that is near dulling (`phases/plan.md`); never proposed for a T3 or T4 outside the last third of its window, but the developer may pick any T3 or above technique, and a pick is shaped as a touch-up too. A quick pass stays a quick pass while nothing is near dulling.
- **Shape.** Any kind a blank can take (body, structural, test, repair; sections 5 to 7 choose it and apply unchanged), cut as small as the technique's point allows: a body blank of at most the size `settings.md` gives, a test touch-up of the number of test members it gives, a structural touch-up cutting only the smallest declarations that show the shape (contract rules unchanged), a repair as always (one bug). Support as at T2.
- **Evidence.** Solved by the check like any blank. Solved with no hint it is a freehand solve (`kind` `freehand`, or `repair` at `rung` 0): section 3 (3b) counts it toward T4, and the new item restarts the clock. Solved with hints it is `aided`: no tier change, but it is still evidence and restarts the clock too. An unsolved touch-up changes nothing.
- A touch-up never changes a tier by itself: only section 3 does.

**Merging** keeps the later `dulled` date of the two entries.
