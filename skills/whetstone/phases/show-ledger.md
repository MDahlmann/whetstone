# Phase: the `/whetstone report` output

`/whetstone report` shows the developer where they stand. It is **generated fresh each time from the learning repo and never saved**: write no file anywhere (not in the learning repo, not in `.git`) and commit nothing. Read `${CLAUDE_SKILL_DIR}/references/ledger.md` and `${CLAUDE_SKILL_DIR}/references/tier-rules.md` (sections 8 and 9) first. It needs only the learning repo (`settings.md`); if there is none, say to run `/whetstone init` and stop.

Read `ledger/index.json`, every technique file in the area folders under `ledger/`, `waivers-and-bypasses.jsonl` and `repos/<repo>.json` (when in an enabled repo). Compute dulling for what you show as `tier-rules.md` section 9 says, but write nothing: if a technique is already due, show the tier it would have dulled to and note that the next session writes it. Then print:

1. **Focus** (only in an enabled repo with a focus): each entry with what it matches now (`ledger.md` "focus", topics matched against the whole ledger): `<entry> (technique)`, `<entry> (area): <its techniques>`, `<entry> (topic): <matching techniques>`, or `<entry> (topic): no matches yet`.
2. **Areas**, sorted by name. Each area's line gives its technique count by tier (`4 techniques: 1×T0, 2×T2, 1×T3`; an area has no tier of its own). Beneath it, its **techniques**, indented, one line each, sorted by name: name, tier (marked `provisional` when it is). For each technique:
   - **dulling**: for an earned T2 to T4 or a provisional T2, the date it dulls (clock start plus the days in `settings.md`; a provisional T2 counts from `claimed`) and `near dulling` when `settings.md` says so; add the latest `dulled` date when there is one. T0, T1 and provisional T1 never dull: say nothing.
   - **appearances**: the count within the appearance window of `settings.md`.
   - **prerequisites**: by name, marking those the ledger doesn't have.
   - **evidence**: counted by kind (freehand, aided, repair, quiz), no dates or deliveries.
3. **Waivers**: date, repo, branch, commits and reason, newest first.
4. **Bypasses**: date, repo, remote branch and number of commits, newest first. State them as facts: no comment, and never advice to change how they work. End the section with one line saying waivers and bypasses never changed a tier.

Nothing code-related appears (the ledger holds none). End by saying the report was generated just now from the ledger and is not stored.
