# Reference: the ledger and the learning repo

Everything about the developer lives in the learning repo (`settings.md` says where), a private git repo that syncs to their own remote (ADR-0004). You write its files directly, exactly in the layouts below: the graders and the next session read them back. Never touch the real `~/learning` in a test or eval run: use the learning repo `settings.md` resolves.

## Layout

```
<learning>/
  ledger/
    index.json                 every technique's name, aliases and parent
    techniques/<slug>.json     one file per technique: tier, provisional state, prerequisites, evidence
  waivers-and-bypasses.jsonl   one JSON object per line
  repos/<repo>.json            the repos whetstone is enabled in (written by init), and each repo's focus
```

## Names and slugs

A **slug** is the name lowercased, `#` written `sharp`, `+` written `plus`, every other run of characters outside `a-z0-9` replaced by one `-`, leading and trailing `-` removed. "C# records" is `csharp-records`; "ASP.NET Core minimal APIs" is `asp-net-core-minimal-apis`.

Two names are the same technique when their slugs are equal, so case, spaces and punctuation don't count. A name matches an entry when its slug equals the slug of the entry's `name` or of any of its `aliases`.

A technique name (and an alias, prerequisite or reason) is one line and holds no `"`, `\`, `[`, `]`, `{` or `}`, and has a non-empty slug. Fix it with the developer if it doesn't.

## `ledger/index.json`

Small, loaded every scan. Names only, never tiers or evidence. **One entry per line**, in exactly this layout:

```json
{
  "techniques": [
    {"name": "ASP.NET Core minimal APIs", "aliases": ["Minimal API endpoints"], "parent": null}
  ]
}
```

- `aliases`: other names that mean the same technique, added when the developer says "same as".
- `parent`: the parent technique's name for a sub-technique, else `null`. A sub-technique has its own index line (so scan and merge find it by name or alias) and no file of its own: its entry lives in its parent's file (below). The index is always kept in step with the files: one line per entry, parents and sub-techniques alike, after every split and merge.

## `ledger/techniques/<slug>.json`

One file per technique, named after the slug of its `name`:

```json
{
  "name": "ASP.NET Core minimal APIs",
  "tier": "T1",
  "provisional": true,
  "claimed": "2026-11-11",
  "prerequisites": ["Dependency injection in ASP.NET Core"],
  "evidence": [],
  "appearances": [],
  "subtechniques": []
}
```

- `tier`: `T0` to `T4`. Only entries without sub-techniques hold a tier: a technique that has sub-techniques has no `tier`, `provisional` or `claimed` of its own (see "Sub-techniques"). Appending evidence does not change `tier` by itself; `tier-rules.md` ("On a passed check") decides promotions and settlements, and is the only thing that edits `tier` or flips `provisional` after the technique is added.
- `provisional`: `true` while the tier is the developer's own rating, not yet confirmed by a blank.
- `claimed`: the date of the self-rating.
- `dulled`: optional, the due date of the entry's latest dulling (`tier-rules.md` section 9, where a solve, never a quiz item, restarts the clock); absent until it first dulls. It is written only by dulling (and kept by a merge), and is a date, nothing else.
- `prerequisites`: techniques to know first, by ledger name where the ledger has them. Each entry, sub-technique or not, keeps its own list, as recorded at the scan.
- `evidence`: what passed checks produced (below).
- `appearances`: times the technique occurred in a delivery without getting a blank (below). A file without the field has none; add it when you first record one.

## Sub-techniques

A technique starts with none. Its `subtechniques` list holds one **entry** per sub-technique, with the same fields and the same evidence, appearances and misses items as a technique file (name, `tier`, `provisional`, `claimed`, `prerequisites`, `evidence`, `appearances`, and `misses` and `dulled` once there is one), written the same way, one item per line:

```json
"subtechniques": [
  {"name": "Request validation filters", "tier": "T2", "provisional": false, "claimed": "2026-10-01", "prerequisites": [], "evidence": [], "appearances": []}
]
```

- **Find an entry by name:** look the name's slug up in the index (names and aliases). A line with a `parent` is a sub-technique: its entry is in the parent's file, in `subtechniques`, found by `name`. Everything this file says about "the technique's file" and `tier-rules.md` says about "the technique" applies to the entry: tier, evidence, appearances, misses, quiz and blank all attach to the entry that was practised.
- **Each entry stands alone.** An evidence, appearance or miss item is appended to one entry only: never to a sibling, and never to the parent. The parent as a whole has no tier of its own, so it takes no evidence while it has sub-techniques; what it earned before the split stays in its `evidence` as history and counts for nothing further.
- **The tier shown for a technique with sub-techniques** is the lowest tier among its sub-techniques (T0 lowest). A provisional tier counts as it is. Compute it when it is asked for (a scan or plan summary, a report); never store it.
- **Split off a sub-technique** (`phases/scan.md` step 3, after the developer agrees): add the entry to the parent's `subtechniques`, with `evidence` and `appearances` empty and the parent's tier: if the parent has no sub-technique yet, move the parent's `tier`, `provisional` and `claimed` into the new entry (leaving them out of the parent), so the split costs no progress; if it has some, copy the lowest tier among them with its `provisional` and `claimed` (the first one in file order on a tie). Its prerequisites are the ones the developer confirmed at the scan. Add its index line `{"name": "<name>", "aliases": [], "parent": "<parent name>"}` after the parent's line. The name must not match any existing entry by slug.
- Sub-techniques do not nest: a sub-technique has no sub-techniques.

## Merging two entries

`phases/merge.md` says when. The result is written as follows; `tier-rules.md` section 8 gives the tier. The entry that stays is the **survivor**, the other the **absorbed** entry; both are top-level techniques without sub-techniques, or two sub-techniques of the same parent.
1. Survivor's `evidence`: both lists, sorted by `date` (a tie keeps the survivor's first), an identical item (same fields) that is in both kept once. Same for `appearances` (an item is a duplicate when its `delivery` and `repo` are equal) and `misses`.
2. `prerequisites`: the union by slug, never the survivor's own name. `claimed`: the earlier date of the two, when the merged entry is provisional. `dulled`: the later of the two, if either has one.
3. `tier` and `provisional`: as `tier-rules.md` section 8 says.
4. Index: the survivor's `aliases` gain the absorbed entry's name and its aliases (skip any that match the survivor already); remove the absorbed entry's line.
5. The absorbed entry goes: delete its file (a top-level technique), or remove it from the parent's `subtechniques`. In every other technique file and sub-technique entry, a prerequisite naming the absorbed entry becomes the survivor's name (once, no duplicate), and nothing else in those files changes.

## Writing the ledger

**Before any write to a technique file, read `${CLAUDE_SKILL_DIR}/references/tier-rules.md`** and apply it; never decide a tier from memory.

**Add a new technique** (the developer chose "new" and rated it):
1. The rating is `T0`, `T1` or `T2`. **Refuse `T3` and `T4`**: a self-rating is at most T2 and always provisional (ADR-0006); higher tiers are earned through blanks. Say so and ask for a rating again. Never rate on the developer's behalf.
2. If the name already matches an entry (by slug), don't add it: it is that entry.
3. Create `ledger/techniques/<slug>.json` as above (for a sub-technique, "Sub-techniques" above instead) with `"provisional": true`, `"claimed"` today, `"evidence": []`, `"subtechniques": []`. A prerequisite that matches a ledger entry is stored under its ledger name.
4. Add one line `{"name": "<name>", "aliases": [], "parent": null}` at the end of the index's list (comma after the previous line), keeping one entry per line.

**Add an alias** (the developer chose "same as X"): add the scan's name to X's `aliases` in the index line, unless it already matches X. If the name already belongs to a different entry, don't: tell the developer.

**Append evidence** when a check is passed (a solved blank: see `phases/check.md`). Add one item to the technique's own `evidence` list, one item per line, in exactly this shape:

```json
{"date": "2026-11-11", "kind": "aided", "repo": "bookshelf", "delivery": "main@af942ae", "rung": 1}
```

`kind` is `freehand` (no hint, `rung` 0), `aided` (any hint; `rung` is the highest used), `repair` (a solved repair; `rung` is the highest hint rung used, 0 if none, and only `rung` 0 counts as freehand for T4) or `quiz`. `repo` is the repo's name, `delivery` the delivery id. Keep the file valid JSON; append, never edit or remove earlier items. Then apply `tier-rules.md` section 3 to the same file.

**A passed quiz question** (`phases/quiz.md`) appends an item of kind `quiz`, with no `rung`, in exactly this shape (it changes no tier and restarts no dulling clock; `tier-rules.md` section 4):

```json
{"date": "2026-11-11", "kind": "quiz", "repo": "bookshelf", "delivery": "main@af942ae"}
```

**A missed quiz question on a provisional technique** adds one entry to a `misses` list in its file (create the key after `evidence` if it is absent; an absent `misses` means none), one entry per line:

```json
{"date": "2026-11-11", "repo": "bookshelf", "delivery": "main@af942ae"}
```

Quiz results are never described beyond these items: no question, answer or code.

The index never gets a tier, evidence, appearances or prerequisites.

**Record an appearance** (a technique the scan found in a delivery that got no blank or quiz question; `phases/plan.md` says when). Add one item to the technique's `appearances`, one item per line, unless an item with this delivery id and repo is there already:

```json
{"date": "2026-11-11", "repo": "bookshelf", "delivery": "main@af942ae"}
```

An appearance counts for priority only while its `date` is within the appearance window of `settings.md`: it counts when `date` is on or after `date -u -d "<window> days ago" +%F` (on macOS `date -u -v-<window>d +%F`), `<window>` being the days `settings.md` gives. Older items stay in the file and are ignored. An appearance never changes a tier.

## `repos/<repo>.json`: focus

Besides `name` and `enabled` (written by init), the file holds the repo's **focus**: up to the focus limit of `settings.md` (3) techniques the developer wants practised first in this repo. Keep one entry per line:

```json
{
  "name": "bookshelf",
  "enabled": "2026-11-01",
  "focus": ["Repository pattern", "C# records"]
}
```

`focus` lists ledger names (the technique must be in the ledger); no field means no focus. Only the developer sets it ("focus on X", "drop X from the focus", in any session): add or remove the name with the Edit tool. If it would make more than the limit, say so and ask which to drop; never choose for them. Whetstone never changes the focus on its own.

## `waivers-and-bypasses.jsonl`

One line per waiver and per bypass. Never changes a tier. Append one line, valid JSON, quotes in the reason escaped:

```json
{"kind": "waiver", "date": "2026-11-11", "repo": "bookshelf", "branch": "main", "delivery": "main@af942ae", "commits": 2, "reason": "Hotfix for the outage"}
```

`commits` is the number of commits in the delivery.

A **bypass** (`phases/bypasses.md`) is one line for a set of commits that reached a remote without an approval. It is recorded once and never changes a tier. `commits` is the count, `shas` the full shas, oldest first (how a commit is known to be recorded already), `remote` a remote-tracking branch holding the newest:

```json
{"kind": "bypass", "date": "2026-11-12", "repo": "bookshelf", "remote": "origin/main", "commits": 2, "shas": ["<full sha>", "<full sha>"]}
```

## Never in the learning repo

- Code, diffs, file paths, or class, method or project names from the developer's repos.
- Anything quoted from the original. Describe techniques and quiz misses in general terms.

Before syncing, check what you wrote: `grep -rnE '\.cs\b|=>|;' <learning>/ledger <learning>/waivers-and-bypasses.jsonl` should find nothing.

## Syncing

At the end of every session that recorded something, commit the whetstone-owned paths and push. `L` is the learning repo; use `(cd "$L" && git ...)` so MSYS-style paths work.

0. If the learning repo isn't a git repository (`git rev-parse --git-dir` fails there), tell the developer to run `/whetstone init`, and stop.
1. The owned paths are those of `.gitattributes ledger repos waivers-and-bypasses.jsonl` that exist. Nothing else the developer keeps there is ever committed.
2. If `git status --porcelain -- <owned paths>` shows changes: `git add -A -- <owned paths>`, then `git commit -q -m "Whetstone session: <repo name> <delivery id>" -- <owned paths>`. The message holds nothing else: no code, no technique details. If the commit fails (no `user.name`/`user.email`), relay it and stop; don't set an identity.
3. If the learning repo has a remote (`git remote`), push the branch: `git push -q <remote> <branch>`. If it is rejected, catch up once with `git pull -q --rebase <remote> <branch>` and push again; if the rebase fails, `git rebase --abort`. On any failure the session stays committed locally: say so, it is pushed after the next session. Don't try to fix the remote.
4. With no remote, say once that the developer can add their own private remote to sync the ledger between machines.
