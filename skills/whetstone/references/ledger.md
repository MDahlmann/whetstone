# Reference: the ledger and the learning repo

Everything about the developer lives in the learning repo, `~/learning` (or `$WHETSTONE_LEARNING_DIR`), a private git repo that syncs to their own remote (ADR-0004). Code never goes there.

**Write it only through the scripts** (`ledger.sh`, `practice.sh`, `waive.sh`, `sync.sh`), never by editing files. The scripts keep a fixed layout they can read back, and they reject names that would break it. You may read the files to understand them.

## Layout

```
~/learning/
  ledger/
    index.json                 every technique's name, aliases and parent
    techniques/<slug>.json     one file per technique: tier, provisional state, prerequisites, evidence
  waivers-and-bypasses.jsonl   one JSON object per line
  repos/<repo>.json            the repos whetstone is enabled in (written by init)
```

## `ledger/index.json`

Small, loaded every scan. It holds names only, never tiers or evidence, so it is never a second source of truth. One entry per line:

```json
{
  "techniques": [
    {"name": "ASP.NET Core minimal APIs", "aliases": ["Minimal API endpoints"], "parent": null}
  ]
}
```

- `name`: the technique's ledger name.
- `aliases`: other names that mean the same technique, added when the developer chooses "same as".
- `parent`: the parent technique's name for a sub-technique, else `null`.

Matching is by slug, so case, spaces and punctuation don't count: "minimal-APIs" matches "Minimal APIs".

## `ledger/techniques/<slug>.json`

One file per technique, named after the slug of its name (`#` becomes `sharp`, `+` becomes `plus`, so "C# records" is `csharp-records.json`).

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

- `tier`: `T0` to `T4`.
- `provisional`: `true` while the tier is the developer's own rating, not yet confirmed by a blank. A self-rating is at most `T2` (ADR-0006).
- `claimed`: the date (UTC, `YYYY-MM-DD`) of the self-rating.
- `prerequisites`: techniques to know first, by ledger name where the ledger has them.
- `evidence`: what passed checks produced, appended by `ledger.sh evidence` (a solved blank: `practice.sh solve`). Each item records `date`, `kind` (`aided`, `freehand`, `repair` or `quiz`), `repo` (the repo's name), `delivery` (the delivery id, `<branch>@<short sha>`) and `rung` (the highest hint rung used, `0` for none).
- `subtechniques`: the technique's sub-techniques, each with the same fields as an entry.

## `waivers-and-bypasses.jsonl`

One line per waiver (and, later, per bypass). Never changes a tier.

```json
{"kind": "waiver", "date": "2026-11-11", "repo": "bookshelf", "branch": "main", "delivery": "main@af942ae", "commits": 2, "reason": "Hotfix for the outage"}
```

## Never in the learning repo

- Code, diffs, file paths, or class, method or project names from the developer's repos.
- Anything quoted from the original. Describe techniques and quiz misses in general terms.
