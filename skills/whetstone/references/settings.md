# Reference: settings and thresholds

The one place every default and threshold lives. Read the value here; never use one from memory, and never repeat one in another file.

## Where things are

| what | where |
|---|---|
| the repo's shared git dir | `git rev-parse --path-format=absolute --git-common-dir` (call it `<common>`) |
| whetstone's per-repo state | `<common>/whetstone/`: `config`, `approvals`, `claude-hook.sh`, `deliveries/<branch slug>/` |
| the repo's name | the name of the main folder, i.e. the folder that holds `<common>` (`basename "$(dirname "<common>")"`) |
| the learning repo | `$WHETSTONE_LEARNING_DIR` if set, else the `learning=` line in `<common>/whetstone/config`, else `$HOME/learning` |
| today's date | `date -u +%F` (UTC, `YYYY-MM-DD`) |

`<common>/whetstone/config` is `key=value` lines written by `init`:

```
marker=WHETSTONE
```

If `<common>/whetstone/config` doesn't exist, the repo isn't enabled: tell the developer to run `/whetstone init`, and stop.

Two optional lines exist for eval fixtures, whose sandbox can only write inside the workspace: `learning=<dir>` (the learning repo) and `practice=<dir>` (the folder practice worktrees go in). The default marker word and the default learning repo for `init` are in `scripts/config.sh`, the only scripted settings.

A **branch slug** is the branch name with every character outside `A-Za-z0-9._-` replaced by `-`.

## Planning, budget and ranking (rules: `phases/plan.md`)

A plan has at most one blank per technique, and its blanks' estimated minutes add up to at most the chosen budget (no other cap on the number of blanks, and no daily cap on budgets).

| setting | value |
|---|---|
| budget small / medium / large | 15 / 30 / 60 minutes (the sizes are in the thresholds table below) |
| estimated minutes per blank, by the technique's tier | T0: 15, T1: 10, T2: 8, T3 and above: 5 (a touch-up) |
| rank score, tier points | T0: 3, T1: 2, T2: 1 |
| rank score, structural bonus | +2 for a candidate whose blank is structural |
| rank score, per appearance in the window | +1, at most 3 appearances counted |
| rank score, miss bonus | +1 per quiz miss on a provisional technique, at most 2 counted |
| near dulling | an earned (not provisional) T3 or T4 whose dulling clock (`tier-rules.md` section 9) has run for at least two thirds of its dulling window (the thresholds table), and not yet dulled; T2 and below are never near dulling |

## Thresholds (spec #1)

Not all are used yet; they are fixed here so later phases read them from one place.

| setting | value |
|---|---|
| budget small / medium / large | 15 / 30 / 60 minutes |
| quiz questions for small / medium / large | 3 / 4 / 5 |
| dulling: T2 / T3 / T4 | 14 / 21 / 60 days without new evidence |
| provisional T2 dulls to provisional T1 after | 14 days from the claim |
| touch-ups are offered in | the last third of the dulling window |
| appearances count for | 90 days from their date (`ledger.md`) |
| focus | at most 3 techniques per repo (stored in the learning repo, `ledger.md`) |
| self-rating | T0 to T2 at most, always provisional (ADR-0006) |
| hint ladder | 3 rungs |

## Blank shapes, primers and settlement (rules: `tier-rules.md`)

| setting | value |
|---|---|
| T0 blank: core tests | 2 to 3, plus one small core piece |
| T1 blank: stub hints | 1 |
| test blank: tests cut (`tier-rules.md` section 7) | 2 to 4 test members for one piece of code |
| primer length | 3 to 5 sentences, for a technique and a sub-technique alike |
| provisional settlement by the first blank | freehand: T3; confirm range (hint rungs 1 to 2): confirmed T2; hint rung 3: corrected T1 |

## Dulling and touch-ups (rules: `tier-rules.md` section 9)

| setting | value |
|---|---|
| dulling clock starts at | the latest date among the entry's evidence items, its `dulled` date and its `claimed` date |
| a provisional T2 dulls to provisional T1 | 14 days after `claimed` (the thresholds table), whatever its evidence |
| touch-up size | a body blank of at most about 10 lines; a test touch-up cuts 1 test member |

## Repairs and T4 (rules: `tier-rules.md` sections 3b and 6)

| setting | value |
|---|---|
| bugs planted per repair | 1 |
| a repair is offered for a technique that is | earned (not provisional) T3 or above |
| attempts to plant a bug that a test of the original catches | 2, then the repair is dropped |
| T4 needs | 3 freehand solves in different deliveries, at least 1 of them a repair |

## Quiz (rules: `phases/quiz.md`, `tier-rules.md` section 4)

| setting | value |
|---|---|
| quiz length | the "quiz questions" row above for the budget size, at most 5, at most one per technique |
| quiz time limit | 5 minutes from the first question, separate from the budget |
| follow-ups per miss | 1 |
