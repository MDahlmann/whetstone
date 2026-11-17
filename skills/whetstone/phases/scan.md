# Phase: scan

Reads the delivery, lists its techniques with their areas, matches them against the ledger, and records new techniques with the developer's self-rating. Read `${CLAUDE_SKILL_DIR}/references/delivery.md` before step 1, and `${CLAUDE_SKILL_DIR}/references/ledger.md` before step 3.

1. **Find the delivery** as `delivery.md` says: the branch, the commits (with author, date and co-author trailers), the id. No branch (detached HEAD): relay it and end the session. No delivery: say so and end the session.

   Open `deliveries/<branch slug>/delivery.json` (`practice-state.md`). Create it if missing, with `branch`, `id`, `commits` and `excluded` empty; otherwise refresh those fields and keep the rest. Commits already in its `excluded` list that are still in the delivery are shown as `[excluded]`.

   **Exclude the developer's own commits.** A delivery can hold commits the developer wrote by hand; those produce no techniques, blanks, evidence or appearances. Only the developer decides which commits are excluded.
   - Look for authorship clues of manual work: no AI co-author trailer where the others have one, a different author or email from the AI's commits, or a message in a different style (such as "wip" or "fix typo").
   - If any commit shows such a clue, or some are already `[excluded]`, list those commits with the clue for each, propose excluding them (only commits that look hand-written, never the AI's own), and ask the developer to confirm or correct the list. Stop and wait for their answer.
   - If no commit looks like manual work and none is excluded, go on without asking.
   - Record the answer in `delivery.json`: `excluded` lists every commit they excluded, as full shas (this replaces any earlier list; with no commits it is empty).
   - If they exclude every commit, the delivery is all their own work: say so, point them to `/whetstone approve`, and end the session.

2. **Read the delivery's changes** as `delivery.md` says, for the included commits only. Take every technique from these alone.

   From the changed files, work out the language. For C#/.NET, read `${CLAUDE_SKILL_DIR}/references/languages/csharp.md` now. Whetstone supports only C#/.NET so far: for any other language, say so, skip to step 4 with no techniques, and offer the waiver.

3. **List the techniques** the delivery exercises, using the language reference for the right size of a technique:
   - A technique is a pattern, a framework capability or a method the developer can learn. Individual API calls are not techniques.
   - Testing techniques (how the tests are written) are techniques of their own, separate from the code they test: one entry shared by all the code it tests, ranked with the code techniques (`tier-rules.md` section 7 says what a blank for one is).
   - List each technique once. A clearly separate capability of a feature (one that can be learned and practised on its own) is a technique of its own; a detail, a variation or another part of the same code belongs to the technique it is part of.
   - Name each technique in general terms that would fit any codebase, such as "ASP.NET Core minimal APIs", with none of the delivery's own class, method, file or project names.
   - Give each technique its **area** (`ledger.md` "Areas"; the language reference gives the size): an existing area where one fits, else a new one named in general terms. A technique the ledger already has keeps its own area (step 4).
   - Work from the delivery alone: the repo's focus plays no part in the scan, only in the plan's ranking.

4. **Match them against the ledger.** Read `<learning>/ledger/index.json` (the learning repo is in `settings.md`; if it doesn't exist, the ledger is empty and `/whetstone init` will create it). For each technique, find the ledger technique whose name or alias has the same slug (`ledger.md`); a match takes that technique's ledger name and area.
   - **Unmatched techniques**: only the developer decides that a new name is the same as a ledger technique. Pick up to three of the closest ledger names by meaning, or none if nothing is close, and offer them in step 5.
   - **Dulling**: apply it to every matched technique, as `tier-rules.md` section 9 says (read it now). The tiers shown in step 5 and used by the plan are the ones after dulling, and each step is announced as a notice in the step 5 message (or at once if the scan shows nothing).
   - **Prerequisites**: propose them for each new technique: the techniques (never areas) someone must know first, in any area, by their ledger names where the ledger has them. They are stored with the technique, and the plan puts a T0 prerequisite in front of its dependent (`phases/plan.md` step 4.4), so propose only real ones.
   - **New names in the slug space**: a new technique or area name must not share a slug with an existing area or technique (`ledger.md` "One slug space"); rename it before showing it.

5. **Show the scan** to the developer in one message:
   - the delivery: branch, id and its commits (excluded ones marked);
   - the techniques already in the ledger, under their ledger names and areas, with their tiers (and the dulling notices, if any);
   - each new technique, with its proposed area (marked `(new area)` when the ledger has no such area yet), its closest ledger names and its proposed prerequisites.

   Then ask, for each new technique:
   - **new**, or **same as** one of the names offered (or any other ledger name); a technique that is the same as X takes X's area;
   - if new, their own rating, **T0 to T2**, with no rating suggested. Show this legend once in the message, word for word:

     ```
     T0  new to you: you haven't used it, or only copied it
     T1  you've met it: you can follow the code and explain what it does
     T2  you could build it yourself with little help
     (T3 and T4 are earned through blanks, never self-rated)
     ```

     The rating is theirs alone to choose and is stored as provisional until a blank confirms it; if they name T3 or T4, say so and ask again;
   - the area: the proposed one stands unless they name another (an existing area or a new one, which passes the slug-space check);
   - whether the prerequisites are right.

   Stop and wait for their answers; the ledger is written only after they have answered.

6. **Record the answers** as `ledger.md` says: "same as X" adds an alias to X (the next scan matches it by itself); "new" adds the technique file in its area's folder and the index line with its area, provisional, with the claim date today. If a name turns out to belong to a ledger technique already, treat it as that technique.

   Set `techniques` in `delivery.json` to the delivery's techniques under their ledger names, in the order listed (the quiz reads it; `practice-state.md`).

   Tell the developer in one line what was added (new areas included) and which aliases were recorded. Then return to `session.md`.
