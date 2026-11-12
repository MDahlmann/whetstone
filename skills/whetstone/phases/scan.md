# Phase: scan

Reads the delivery, lists its techniques, matches them against the ledger, and records new techniques with the developer's self-rating. Read `${CLAUDE_SKILL_DIR}/references/delivery.md` before step 1, and `${CLAUDE_SKILL_DIR}/references/ledger.md` before step 4.

1. **Find the delivery** as `delivery.md` says: the branch, the commits (with author, date and co-author trailers), the id. No branch (detached HEAD): relay it and end the session. No delivery: say so and end the session.

   Open `deliveries/<branch slug>/delivery.json` (`practice-state.md`). Create it if missing, with `branch`, `id`, `commits` and `excluded` empty; otherwise refresh those fields and keep the rest. Commits already in its `excluded` list that are still in the delivery are shown as `[excluded]`.

   **Exclude the developer's own commits.** A delivery can hold commits the developer wrote by hand. Those produce no techniques, blanks, evidence or appearances. Look at the authorship clues: a commit that looks like manual work has no AI co-author trailer where the others have one, a different author or email from the AI's commits, or a message in a different style (such as "wip" or "fix typo"). If any commit looks like that, or some are already `[excluded]`, list those commits with the clue for each, propose excluding them, and ask the developer to confirm or correct the list. Stop and wait. Only the developer decides. Never exclude a commit to make the delivery smaller, and never propose excluding the AI's own commits. If no commit looks like manual work and none is excluded, don't ask; go on.

   Record their answer in `delivery.json`: `excluded` lists every commit they excluded, as full shas (this replaces any earlier list; with no commits it is empty). If they exclude every commit, the delivery is all their own work: say so, point them to `/whetstone approve`, and end the session.

2. **Read the delivery's changes** as `delivery.md` says, for the included commits only. Take every technique from these alone, never from an excluded commit's changes.

   From the changed files, work out the language. For C#/.NET, read `${CLAUDE_SKILL_DIR}/references/languages/csharp.md` now. Whetstone supports only C#/.NET so far: for any other language, say so, skip to step 4 with no techniques, and offer the waiver.

3. **List the techniques** the delivery exercises, using the language reference for the right size of a technique:
   - A technique is a pattern, a framework capability or a method the developer can learn. Individual API calls are not techniques.
   - Testing techniques (how the tests are written) are techniques of their own, separate from the code they test: one entry shared by all the code it tests, ranked with the code techniques (`tier-rules.md` section 7 says what a blank for one is).
   - List each technique once. A technique starts without sub-techniques and the ledger should not fill up with small entries: **split off a sub-technique only when the delivery exercises a clearly separate part** of a technique (a part that can be learned and practised on its own, such as one distinct capability of a framework feature), not for a detail, a variation or a part of the same code. When it does, list that part as a sub-technique of the technique, named like any technique (general terms, never the delivery's names). A technique that already has sub-techniques in the ledger is listed by the sub-technique(s) the delivery exercises; a part of it that no sub-technique covers is a new split.
   - Name each technique in general terms that would fit any codebase, such as "ASP.NET Core minimal APIs". Never use the delivery's own class, method, file or project names (ADR-0004).

4. **Match them against the ledger.** Read `<learning>/ledger/index.json` (the learning repo is in `settings.md`; if it doesn't exist, the ledger is empty and `/whetstone init` will create it). For each technique, find the entry whose name or alias has the same slug (`ledger.md`). Only the developer decides that a new name is the same as a ledger entry: for each technique that doesn't match, pick up to three of the closest ledger names by meaning, or none if nothing is close, and offer them in step 5. A name that matches a sub-technique in the index is that sub-technique. **Then apply dulling** to every matched entry (a sub-technique's own entry), as `tier-rules.md` section 9 says (read it now): tiers shown in step 5 and used by the plan are the ones after dulling, and each step is announced as a notice in the step 5 message (or at once if the scan shows nothing). Also propose its prerequisites (a new technique's or sub-technique's): the techniques someone must know first, by their ledger names where the ledger has them; they are stored with the entry.

5. **Show the scan** to the developer in one message:
   - the delivery: branch, id and its commits (excluded ones marked);
   - the techniques already in the ledger, under their ledger names (and the dulling notices, if any);
   - each new technique, with its closest ledger names and proposed prerequisites;
   - each proposed sub-technique, under its parent: say it is split off the parent, that it starts at the parent's tier (name it) and then moves on its own, and show its proposed prerequisites. A technique shows the lowest tier among its sub-techniques.

   Then ask, for each new technique (not for a sub-technique, which needs no rating):
   - **new**, or **same as** one of the names offered (or any other ledger name);
   - if new, their own rating, **T0 to T2**: T0 = new to them; T1 = they've met it and can follow it; T2 = they could build it themselves with little help. A self-rating can't be higher than T2, and it is stored as provisional until a blank confirms it (ADR-0006). If they name T3 or T4, say that a self-rating tops out at T2 and ask again. Never suggest a rating for them;
   - whether the prerequisites are right.

   For each proposed sub-technique ask only: **split** it off (or **not**: then the delivery's work counts for the parent as a whole, if the parent has no sub-techniques; otherwise drop it from the scan's list), and whether its prerequisites are right. Never split without a yes. A sub-technique whose parent is itself new is added after the parent is rated.

   Stop and wait for their answers. Write nothing to the ledger before they have answered.

6. **Record the answers** as `ledger.md` says: "same as X" adds an alias to X (the next scan matches it by itself); "new" adds the technique file and the index line, provisional, with the claim date today. A split adds the sub-technique as `ledger.md` "Sub-techniques" says. If a name turns out to belong to an entry already, treat the technique as that entry.

   Set `techniques` in `delivery.json` to the delivery's techniques (sub-techniques under their own names, not their parent's) under their ledger names, in the order listed (the quiz reads it; `practice-state.md`).

   Tell the developer in one line what was added (splits included) and which aliases were recorded. Then return to `session.md`.
