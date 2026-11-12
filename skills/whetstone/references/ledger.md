# Reference: the ledger and the learning repo

Everything about the developer lives in the learning repo (`settings.md` says where), a private git repo that syncs to their own remote (ADR-0004). You write its files directly, exactly in the layouts below: the graders and the next session read them back. Never touch the real `~/learning` in a test or eval run: use the learning repo `settings.md` resolves.

## Layout

```
<learning>/
  ledger/
    index.json                 every technique's name, aliases and parent
    techniques/<slug>.json     one file per technique: tier, provisional state, prerequisites, evidence
  waivers-and-bypasses.jsonl   one JSON object per line
  repos/<repo>.json            the repos whetstone is enabled in (written by init)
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
- `parent`: the parent technique's name for a sub-technique, else `null`.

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
  "subtechniques": []
}
```

- `tier`: `T0` to `T4`. Only entries without sub-techniques hold a tier. Appending evidence does not change `tier` by itself; `tier-rules.md` ("On a passed check") decides promotions and settlements, and is the only thing that edits `tier` or flips `provisional` after the technique is added.
- `provisional`: `true` while the tier is the developer's own rating, not yet confirmed by a blank.
- `claimed`: the date of the self-rating.
- `prerequisites`: techniques to know first, by ledger name where the ledger has them.
- `evidence`: what passed checks produced (below).

## Writing the ledger

**Before any write to a technique file, read `${CLAUDE_SKILL_DIR}/references/tier-rules.md`** and apply it; never decide a tier from memory.

**Add a new technique** (the developer chose "new" and rated it):
1. The rating is `T0`, `T1` or `T2`. **Refuse `T3` and `T4`**: a self-rating is at most T2 and always provisional (ADR-0006); higher tiers are earned through blanks. Say so and ask for a rating again. Never rate on the developer's behalf.
2. If the name already matches an entry (by slug), don't add it: it is that entry.
3. Create `ledger/techniques/<slug>.json` as above with `"provisional": true`, `"claimed"` today, `"evidence": []`, `"subtechniques": []`. A prerequisite that matches a ledger entry is stored under its ledger name.
4. Add one line `{"name": "<name>", "aliases": [], "parent": null}` at the end of the index's list (comma after the previous line), keeping one entry per line.

**Add an alias** (the developer chose "same as X"): add the scan's name to X's `aliases` in the index line, unless it already matches X. If the name already belongs to a different entry, don't: tell the developer.

**Append evidence** when a check is passed (a solved blank: see `phases/check.md`). Add one item to the technique's own `evidence` list, one item per line, in exactly this shape:

```json
{"date": "2026-11-11", "kind": "aided", "repo": "bookshelf", "delivery": "main@af942ae", "rung": 1}
```

`kind` is `freehand` (no hint, `rung` 0), `aided` (any hint; `rung` is the highest used), `repair` or `quiz`. `repo` is the repo's name, `delivery` the delivery id. Keep the file valid JSON; append, never edit or remove earlier items. Then apply `tier-rules.md` section 3 to the same file.

**A passed quiz question** (`phases/quiz.md`) appends an item of kind `quiz`, with no `rung`, in exactly this shape, then `tier-rules.md` section 4 applies:

```json
{"date": "2026-11-11", "kind": "quiz", "repo": "bookshelf", "delivery": "main@af942ae"}
```

**A missed quiz question on a provisional technique** adds one entry to a `misses` list in its file (create the key after `evidence` if it is absent; an absent `misses` means none), one entry per line:

```json
{"date": "2026-11-11", "repo": "bookshelf", "delivery": "main@af942ae"}
```

Quiz results are never described beyond these items: no question, answer or code.

The index never gets a tier, evidence or prerequisites.

## `waivers-and-bypasses.jsonl`

One line per waiver (and, later, per bypass). Never changes a tier. Append one line, valid JSON, quotes in the reason escaped:

```json
{"kind": "waiver", "date": "2026-11-11", "repo": "bookshelf", "branch": "main", "delivery": "main@af942ae", "commits": 2, "reason": "Hotfix for the outage"}
```

`commits` is the number of commits in the delivery.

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
