# Phase: scan

Reads the delivery, lists its techniques, matches them against the ledger, and records new techniques with the developer's self-rating. Read `${CLAUDE_SKILL_DIR}/references/ledger.md` before step 5.

Scripts are in `${CLAUDE_SKILL_DIR}/scripts/`; run them from the repo with the Bash tool as `sh "<path>" ...`.

1. **Find the delivery.**

   ```
   sh "${CLAUDE_SKILL_DIR}/scripts/delivery.sh" show
   ```

   - Exit `0`: it prints the branch, the delivery id and its commits, newest first, with author and date.
   - Exit `3`: there is no delivery (everything is approved or already pushed). Say so and end the session; there is nothing to finish.
   - Exit `1`: relay the message (for example a detached HEAD) and end the session.

2. **Read the delivery's changes.**

   ```
   sh "${CLAUDE_SKILL_DIR}/scripts/delivery.sh" log
   ```

   From the changed files, work out the language. For C#/.NET, read `${CLAUDE_SKILL_DIR}/references/languages/csharp.md` now. Whetstone supports only C#/.NET so far: for any other language, say so, skip to step 4 with no techniques, and offer the waiver.

3. **List the techniques** the delivery exercises, using the language reference for the right size of a technique:
   - A technique is a pattern, a framework capability or a method the developer can learn. Individual API calls are not techniques.
   - Testing techniques (how the tests are written) are techniques of their own, separate from the code they test.
   - List each technique once, as a whole. Don't split techniques into sub-techniques yet.
   - Name each technique in general terms that would fit any codebase, such as "ASP.NET Core minimal APIs". Never use the delivery's own class, method, file or project names (ADR-0004).

4. **Match them against the ledger.** Get every name and alias once:

   ```
   sh "${CLAUDE_SKILL_DIR}/scripts/ledger.sh" names
   ```

   Then, for each technique, check it with `ledger.sh match "<name>"`; exit `0` prints the ledger name it already is, and exit `1` means it is new. Only the developer decides that a new name is the same as a ledger entry: for each technique that doesn't match, pick up to three of the closest ledger names by meaning, or none if nothing is close, and offer them in step 5. Also propose its prerequisites: the techniques someone must know first, by their ledger names where the ledger has them.

5. **Show the scan** to the developer in one message:
   - the delivery: branch, id and its commits as `delivery.sh show` printed them;
   - the techniques already in the ledger, under their ledger names;
   - each new technique, with its closest ledger names and proposed prerequisites.

   Then ask, for each new technique:
   - **new**, or **same as** one of the names offered (or any other ledger name);
   - if new, their own rating, **T0 to T2**: T0 = new to them; T1 = they've met it and can follow it; T2 = they could build it themselves with little help. A self-rating can't be higher than T2, and it is stored as provisional until a blank confirms it (ADR-0006). Never suggest a rating for them;
   - whether the prerequisites are right.

   Stop and wait for their answers.

6. **Record the answers.**
   - Same as X: `sh "${CLAUDE_SKILL_DIR}/scripts/ledger.sh" alias "<X>" "<your name for it>"`. Next time the scan's name matches X by itself.
   - New: `sh "${CLAUDE_SKILL_DIR}/scripts/ledger.sh" add "<name>" <T0|T1|T2> ["<prerequisite>" ...]`.
   - On exit `3` the name already belongs to a ledger entry (the message says which); treat the technique as that entry. On exit `2` the name or tier was rejected; fix it with the developer and try again.

   Tell the developer in one line what was added and which aliases were recorded. Then return to `session.md`.
