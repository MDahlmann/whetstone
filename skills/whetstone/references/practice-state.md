# Reference: the practice worktree and the delivery's working state

## Working state

A delivery's working state lives only inside the repo's `.git`, never committed or synced: `<common>/whetstone/deliveries/<branch slug>/` (`settings.md` explains `<common>` and the slug). It is shared by the main folder and the practice worktree. Write its files directly, valid JSON, rewriting the whole file on each change.

`delivery.json`:

```json
{
  "branch": "main",
  "id": "main@af942ae",
  "commits": ["<full sha, oldest first>", "..."],
  "excluded": [],
  "original": null,
  "worktree": null,
  "opened": null,
  "practiced": null,
  "rebase_onto": null,
  "budget": null,
  "choice": null,
  "techniques": [],
  "blanks": [],
  "quiz": null
}
```

- `techniques`: the ledger names of the techniques the scan settled for this delivery, in the order the scan listed them (set at scan step 6).
- `quiz`: `null` until the quiz is set up, then `{"status": "open", "techniques": ["<ledger name>"], "next": 0, "started": 1760000000, "asking": null, "question": null}`. `techniques` are the quiz's questions, in order; `next` the index of the current one; `started` the epoch seconds of setup (for the time limit); `asking` `null`, `question` or `followup`; `question` the question being waited on, one plain line. `status` becomes `done` when the quiz ends (`phases/quiz.md`). The question text lives here because it may name the delivery's code; it never goes to the learning repo.

- Created at the scan (`branch`, `id`, `commits`, `excluded`). Each scan refreshes those four and keeps the rest.
- `original`: the delivery's last commit, set when the practice worktree is opened. `worktree`: its absolute path. `opened`: the date.
- `practiced`: the sha of the developer's commit once committed (or of the original/new tip if nothing of theirs ships). `rebase_onto`: the branch's new tip while a rebase waits on a conflict.
- `budget`, `choice`: the developer's decision at the plan (`phases/plan.md` step 7): `budget` is `small`, `medium` or `large`; `choice` is `accepted` (the proposed plan as shown), `picked` (they changed the blanks) or `quick-pass` (nothing needed practice; no budget). Both `null` until then; a file without them counts as `null`.
- `blanks`: one object per blank, in the order registered:
  `{"n": 1, "status": "open", "kind": "body", "file": "src/Foo.cs", "technique": "<ledger name>", "rung": 0, "scene": "<one line>"}`
  - `n`: the blank's number. It never changes and is never reused while the delivery is open: the next blank is the highest `n` plus one.
  - `status`: `open`, then `solved`, then `mine` or `original` once the developer has chosen at the reveal.
  - `kind`: `body`, `structural` (`tier-rules.md` section 5), `repair` (section 6) or `test` (section 7); a blank without it is `body`. A test blank (section 7) has `"covers": "src/Foo.cs"`, the code under test, which is never cut; its `file` is the test file and its `technique` the testing technique. A repair also has `"bug": "<one plain line>"`, set when the bug is planted (no quotes, backslashes, backticks or `$`). A structural blank also has `"parts": ["src/Program.cs", ...]`: the other files cut as parts of it (declarations of the same blank, or widened callers), each with the blank's marker once.
  - `file`: path relative to the repo root (the core piece's or mechanism's file). A T0 blank with a test part also has `"tests": ["tests/FooTests.cs", ...]`: the test files whose cut test members are parts of this blank (`tier-rules.md` section 1). Every cut member in a blank, test or not, carries the blank's marker. `rung`: the highest hint rung given (0 to 3).
- `scene`: blank n's scene (see `phases/practice.md`) as one line of plain text inside the blank object, with no quotes, backslashes, backticks or `$` in it. It lives in `delivery.json` because Claude Code only lets a plain shell write create `.json` files under `.git`.

## Is a practice open?

Read `deliveries/<branch slug>/delivery.json` for the current branch. A practice is open when the file exists and `worktree` is a path that `git worktree list --porcelain` still lists. From inside the practice worktree (a detached HEAD) find the state dir whose `worktree` is `git rev-parse --show-toplevel`.

## Which stage a stopped session is at

Check in this order:

| stage | when |
|---|---|
| `conflict` | a rebase is in progress in the practice worktree (`git -C <worktree> rev-parse --git-path rebase-merge` or `rebase-apply` is an existing directory) |
| `push` | `practiced` is set: committed and approved, push and close are left |
| `practice` | there are no blanks, or any blank is `open` |
| `reveal` | every blank is solved or chosen, and some are `solved` (not yet `mine`/`original`) |
| `quiz` | every blank is `mine` or `original`, and `quiz` is `null` or its `status` is `open` |
| `finish` | every blank is `mine` or `original`, `quiz.status` is `done`, nothing committed |

## Opening the practice worktree

1. **Where**: `<parent>/<repo name>-practice-<branch slug>`, where `<parent>` is the `practice=` line of the config if there is one, else the folder that holds the repo's main folder (next to the repo). **Never under the learning repo**: resolve both paths (`cd "$(dirname "<path>")" && pwd -P`) and if the practice path is the learning repo or inside it, stop and tell the developer; code never goes there. If the path already exists, stop and tell the developer to move it aside.
2. `git worktree add -q --detach "<path>" <original>`. The main folder stays as it is, so the developer's AI can carry on there; leave the main folder untouched while the practice is open.
3. Set `original`, `worktree` (the absolute path as `git -C "<path>" rev-parse --show-toplevel` prints it) and `opened` in `delivery.json`.

## Practice notes

The developer's reference for the open practice: the full hand-over and every hint given, so the chat only has to point to it. It lives **beside the worktree, never in it**, at `<worktree>.md` (the worktree's path with `.md` added), so it is in no repo and can never be committed. Write and edit it with the Write and Edit tools.

- **A view, never state.** `delivery.json` stays the only source of rungs, statuses and scenes; never read anything back from the notes. If the developer edits them, nothing changes.
- **The same rules as the chat:** nothing from the original until the reveal, no test content for sealed tests, nothing a rung hasn't given yet.
- **Layout**, in this order:
  1. a title naming the delivery (branch and id), and one line: the practice worktree's path, and that this file is removed when the delivery is finished;
  2. **Primers**: one per T0 or T1 technique (`tier-rules.md` section 2);
  3. one section per blank, in number order, headed `Blank <n>: <file>, <member> (<kind>)`, with `[open]` after it until solved, then `[solved]`. Under it: the file as a link relative to the notes (`<worktree folder name>/<file>`), the scene, the kind's notes from `phases/practice.md` step 5 (a structural blank's files and that the build fails until it is filled; sealed tests not to be opened), and a **Hints** list, empty at first;
  4. **How to go on**: "blank n done", "hint for blank n", or stop for now.
- **Who writes what:** the practice phase writes the file at the hand-over and adds a section for each blank registered later (practice step 1); the hint phase appends each rung to its blank's Hints; the check sets a solved blank's `[solved]`; the reveal adds a **Reveal** section under each solved blank (`phases/reveal.md`), and keeps its copies of the original in `<worktree>.reveal/`, beside the notes. The close removes both (`finishing.md` section 7).
- **Missing on resume** (deleted by the developer): write it again from `delivery.json`. Earlier hints are not recorded anywhere else, so their lists stay empty; say so once.

## Registering a blank

1. The technique must be in the ledger (matched by name, `ledger.md`). The file must exist in the original (`git cat-file -e <original>:<file>`), relative to the repo root with no `..`.
2. A test blank: `file` holds the test members to cut (`settings.md`) and `covers` exists in the original.
3. If any commit is excluded, the file (and each of a structural blank's `parts`) must have been changed by an included commit: `git diff-tree --no-commit-id --name-only -r <included sha>` lists it for at least one included sha. Blanks come only from the AI's commits.
4. The scene is not empty (see `phases/practice.md`).
5. Add the blank object to `delivery.json` with the next `n`, `"status": "open"`, its `kind` (and `parts` if structural), `"rung": 0`; its `scene` is the scene.

The marker for blank n is `<WORD> <n>` with the repo's marker word (`config`); the language reference says how it is written in code.

## Checking the cut

The blanks are uncommitted changes on the original in the practice worktree. Before handing over, all of this must hold; fix and recheck otherwise:

1. `git -C "<worktree>" rev-parse HEAD` is the original: the practice worktree has no commits of its own.
2. Each open blank's marker occurs in its file exactly once: `grep -cE '(^|[^A-Za-z0-9_])<WORD> <n>([^0-9]|$)' "<worktree>/<file>"` prints `1`. For a blank with a test part, the same count in each of its `tests` files is the number of test members cut there (at least 1), and the T0 plan's number of tests in total. A structural blank's marker occurs once in each of its `parts` files too.
3. `git -C "<worktree>" diff --name-only <original>` lists only files that hold a blank (its `file`, one of its `tests` or one of its `parts`). Untracked files (build output) never count and are never committed.
4. If any commit is excluded: the cut removes at least one line an included commit wrote. For each hunk `git -C "<worktree>" diff -U0 <original> -- <file>` shows with removed lines (`@@ -start,len`), `git -C "<worktree>" blame --porcelain -L start,+len <original> -- <file>` names the commits; at least one must be an included sha.
5. Build it as the language reference says. Body blanks keep the code compiling, so a failed build means the cut is wrong. A structural blank breaks the build on purpose (the plan said so): the build must fail, and only with errors about the names the blank removed (missing types, members or registrations), never a syntax error or an error in code outside the blank. A build that passes with a structural blank in means a declaration is still there: cut again. If the build can't run on this machine, say so once and go on.
6. A repair: the build passes, and the language reference's repair proof holds (the tests passed before the bug was planted, and at least one fails with it).

## Resuming

When the session starts and a practice is open, skip the scan and plan. Tell the developer in one line where it stopped. Blanks keep their numbers, statuses and rungs; they are not registered again or renumbered. Cut an open blank only if its file (and each of its `parts`) in the worktree is still exactly the original's (`git -C "<worktree>" diff --quiet <original> -- <file>` succeeds). A blank whose marker is gone but whose file differs has been filled by the developer: leave it untouched until they say "blank n done". Don't hand over again: point to the practice notes (rewriting them if missing, "Practice notes" above) and name the blanks still `open`, one line each. The next hint on a blank is the rung after the one already given. Continue from the stage (`session.md`).
