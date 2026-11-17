# Reference: the ledger and the learning repo

Everything about the developer lives in the learning repo (`settings.md` says where), a private git repo that syncs to their own remote. You write its files directly, exactly in the layouts below: the graders and the next session read them back. Never touch the real `~/learning` in a test or eval run: use the learning repo `settings.md` resolves.

## Layout

```
<learning>/
  ledger/
    index.json                 every technique's name, aliases and area
    <area slug>/<slug>.json    one file per technique, in its area's folder: tier, provisional state, prerequisites, evidence
  waivers-and-bypasses.jsonl   one JSON object per line
  repos/<repo>.json            the repos whetstone is enabled in (written by init), and each repo's focus
```

## Names and slugs

A **slug** is the name lowercased, `#` written `sharp`, `+` written `plus`, every other run of characters outside `a-z0-9` replaced by one `-`, leading and trailing `-` removed. "C# records" is `csharp-records`; "ASP.NET Core minimal APIs" is `asp-net-core-minimal-apis`.

Two names are the same technique when their slugs are equal, so case, spaces and punctuation don't count. A name matches a technique when its slug equals the slug of the technique's `name` or of any of its `aliases`.

**One slug space.** No two techniques share a slug, whatever their areas, and no area shares a slug with a technique (name or alias). Check a new technique's name against the area names, and a new area's name against the technique names and aliases; on a clash, fix the name with the developer.

A technique name (and an area name, alias, focus entry, prerequisite or reason) is one line and holds no `"`, `\`, `[`, `]`, `{` or `}`, and has a non-empty slug. Fix it with the developer if it doesn't.

## `ledger/index.json`

Small, loaded every scan. Names only, never tiers or evidence. **One technique per line**, in exactly this layout:

```json
{
  "techniques": [
    {"name": "ASP.NET Core minimal APIs", "aliases": ["Minimal API endpoints"], "area": "ASP.NET Core"}
  ]
}
```

- `aliases`: other names that mean the same technique, added when the developer says "same as".
- `area`: the name of the technique's area (below), spelled exactly as the area's other lines spell it.

The index is always kept in step with the files: one line per technique file, after every add, move, rename and merge.

## Areas

An **area** is a broad field that groups techniques (`ASP.NET Core`, `Testing`, `Microservices`; the language reference gives the size). Every technique belongs to exactly one area. An area has no tier, evidence, dulling or file: it is the `area` value of its techniques' index lines and the folder `ledger/<area slug>/` that holds their files. It exists while one technique names it; when its last technique leaves, delete the empty folder.

- **New area:** only with a new technique whose scan answer accepted it (`phases/scan.md`). Its name passes the slug-space check above.
- **Move a technique** (`/whetstone area move X to Y`, `phases/areas.md`): change the `area` of X's index line to Y and move its file into Y's folder (`mv`, creating the folder for a new area). A new Y passes the slug-space check. The focus is unchanged.
- **Rename an area** (`/whetstone area rename A to B`, `phases/areas.md`): rewrite `area` on every line naming A to B and move A's files into B's folder. If B already exists, the two areas become one. A new B passes the slug-space check. Then update the focus ("focus" below).

Whetstone never moves a technique or renames an area on its own.

## `ledger/<area slug>/<slug>.json`

One file per technique, in its area's folder, named after the slug of its `name`:

```json
{
  "name": "ASP.NET Core minimal APIs",
  "tier": "T1",
  "provisional": true,
  "claimed": "2026-11-11",
  "prerequisites": ["Dependency injection in ASP.NET Core"],
  "evidence": [],
  "appearances": []
}
```

- `tier`: `T0` to `T4`. Appending evidence does not change `tier` by itself; `tier-rules.md` ("On a passed check") decides promotions and settlements, and is the only thing that edits `tier` or flips `provisional` after the technique is added.
- `provisional`: `true` while the tier is the developer's own rating, not yet confirmed by a blank.
- `claimed`: the date of the self-rating.
- `dulled`: optional, the due date of the technique's latest dulling (`tier-rules.md` section 9, where a solve, never a quiz item, restarts the clock); absent until it first dulls. It is written only by dulling (and kept by a merge), and is a date, nothing else.
- `prerequisites`: techniques to know first, in any area, by ledger name where the ledger has them; never an area. Recorded at the scan. Used only by the plan's ranking: a T0 prerequisite in the same delivery ranks just in front of its dependent (`phases/plan.md` step 4.4).
- `evidence`: what passed checks produced (below).
- `appearances`: times the technique occurred in a delivery without getting a blank (below). A file without the field has none; add it when you first record one.

## Merging two techniques

`phases/merge.md` says when. The result is written as follows; `tier-rules.md` section 8 gives the tier. The technique that stays is the **survivor**, the other the **absorbed** technique; they may be in different areas, and the survivor keeps its own.
1. Survivor's `evidence`: both lists, sorted by `date` (a tie keeps the survivor's first), an identical item (same fields) that is in both kept once. Same for `appearances` (an item is a duplicate when its `delivery` and `repo` are equal) and `misses`.
2. `prerequisites`: the union by slug, never the survivor's own name. `claimed`: the earlier date of the two, when the merged technique is provisional. `dulled`: the later of the two, if either has one.
3. `tier` and `provisional`: as `tier-rules.md` section 8 says.
4. Index: the survivor's `aliases` gain the absorbed technique's name and its aliases (skip any that match the survivor already); remove the absorbed technique's line.
5. The absorbed technique goes: delete its file (and its area's folder, if that leaves it empty). In every other technique file, a prerequisite naming the absorbed technique becomes the survivor's name (once, no duplicate), and nothing else in those files changes.
6. Update the focus ("focus" below): an entry naming the absorbed technique becomes the survivor's name.

## Writing the ledger

**Add a new technique** (the developer chose "new", rated it and accepted or named its area):
1. The developer's rating is `T0`, `T1` or `T2`: a self-rating is at most T2 and always provisional; higher tiers are earned through blanks. If they give `T3` or `T4`, say so and ask for a rating again.
2. If the name already matches a technique (by slug), don't add it: it is that technique.
3. Create `ledger/<area slug>/<slug>.json` as above (creating the folder for a new area) with `"provisional": true`, `"claimed"` today, `"evidence": []`, `"appearances": []`. A prerequisite that matches a ledger technique is stored under its ledger name.
4. Add one line `{"name": "<name>", "aliases": [], "area": "<area name>"}` at the end of the index's list (comma after the previous line), keeping one technique per line. An existing area keeps its exact spelling.

**Add an alias** (the developer chose "same as X"): add the scan's name to X's `aliases` in the index line, unless it already matches X. If the name already belongs to a different technique or to an area, don't: tell the developer.

**Append evidence** when a check is passed (a solved blank: see `phases/check.md`). Add one item to the technique's own `evidence` list, one item per line, in exactly this shape:

```json
{"date": "2026-11-11", "kind": "aided", "repo": "bookshelf", "delivery": "main@af942ae", "rung": 1}
```

`kind` is `freehand` (no hint, `rung` 0), `aided` (any hint; `rung` is the highest used), `repair` (a solved repair; `rung` is the highest hint rung used, 0 if none, and only `rung` 0 counts as freehand for T4) or `quiz`. `repo` is the repo's name, `delivery` the delivery id. Only append; earlier items stay as they are. Then apply `tier-rules.md` section 3 to the same file.

**A passed quiz question** (`phases/quiz.md`) appends an item of kind `quiz`, with no `rung`, in exactly this shape:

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

Besides `name` and `enabled` (written by init), the file holds the repo's **focus**: up to the focus limit of `settings.md` (3) entries for what the developer wants practised first in this repo. Keep one entry per line:

```json
{
  "name": "bookshelf",
  "enabled": "2026-11-01",
  "focus": ["Repository pattern", "ASP.NET Core", "Microservices"]
}
```

An entry is a plain string in general terms (the name rules above; no repo, project, class or file names): a technique name, an area name, or a **topic** the ledger doesn't have yet. It is never written to the ledger. No field means no focus.

**Matching an entry**, whenever a phase needs it, in this order:
1. its slug matches a technique (name or alias): that technique;
2. its slug matches an area: every technique of that area;
3. otherwise it is a topic: the techniques at hand (the delivery's at a plan, the whole ledger in show-ledger) whose subject falls squarely within it, judged by meaning. A technique that only touches the topic in passing does not match.

**Setting it.** Only the developer sets it (at init, or "focus on X", "drop X from the focus", in any session): add or remove the entry with the Edit tool. If it would make more than the limit, say so and ask which to drop. Whetstone changes it on its own only as part of the developer's area rename or merge: in every `repos/*.json`, an entry whose slug matches the old name becomes the new name, and that command's notice says so (`focus in bookshelf: <old> -> <new>`). A topic entry is never rewritten.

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

Before syncing, check what you wrote: `grep -rnE '\.cs\b|=>|;' <learning>/ledger <learning>/repos <learning>/waivers-and-bypasses.jsonl` should find nothing.

## Syncing

At the end of every session that recorded something, commit the whetstone-owned paths and push. `L` is the learning repo; use `(cd "$L" && git ...)` so MSYS-style paths work.

0. If the learning repo isn't a git repository (`git rev-parse --git-dir` fails there), tell the developer to run `/whetstone init`, and stop.
1. The owned paths are those of `.gitattributes ledger repos waivers-and-bypasses.jsonl` that exist. Nothing else the developer keeps there is ever committed.
2. If `git status --porcelain -- <owned paths>` shows changes: `git add -A -- <owned paths>`, then `git commit -q -m "Whetstone session: <repo name> <delivery id>" -- <owned paths>`. The message holds nothing else: no code, no technique details. If the commit fails (no `user.name`/`user.email`), relay it and stop; don't set an identity.
3. If the learning repo has a remote (`git remote`), push the branch: `git push -q <remote> <branch>`. If it is rejected, catch up once with `git pull -q --rebase <remote> <branch>` and push again; if the rebase fails, `git rebase --abort`. On any failure the session stays committed locally: say so, it is pushed after the next session. Don't try to fix the remote.
4. With no remote, say once that the developer can add their own private remote to sync the ledger between machines.
