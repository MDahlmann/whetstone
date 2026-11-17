# whetstone

**Keep your own coding skills sharp while an AI writes most of your code.**

whetstone is a Claude Code plugin. After your AI commits a piece of work, and before it is pushed, whetstone cuts a few *blanks* out of the code for you to fill in yourself, quizzes you on the rest, and records how you did in a private learning *ledger* (`~/learning`). Over time the ledger shows which techniques you really know, which you lean on the AI for, and which are going rusty.

The push is locked until you have either practised on the delivery or explicitly waived it, so the habit sticks.

> Domain terms (technique, tier, blank, delivery, …) are defined in [GLOSSARY.md](GLOSSARY.md); design decisions are in [docs/adr/](docs/adr/).

## The idea in brief

- **Delivery**: the AI's commits on a branch since it was last approved (or since it split off). whetstone handles one delivery at a time.
- **Technique**: something the delivery uses, such as "Repository pattern" or "Unit testing with xUnit". Each has an entry in your ledger.
- **Tier**: how well you know a technique, from **T0** (unknown) to **T4** (fluent). Tiers only rise on evidence: blanks you solve, especially freehand (without hints). A tier left unpractised for too long *dulls* and drops a step.
- **Blank**: a piece of the AI's code removed for you to rewrite. Its shape depends on your tier, from a small core piece with visible tests (T0) to the whole mechanism with tests sealed (T2 and up).
- **Original**: the AI's code. You agree not to look at it until you're done; afterwards whetstone shows it next to yours.

## Install (local)

```
claude --plugin-dir /path/to/whetstone           # one session
claude plugin marketplace add /path/to/whetstone # persistent
claude plugin install whetstone@whetstone-dev
```

## Commands

| command | what it does |
|---|---|
| `/whetstone init` | Enables whetstone in the current repo: installs the push lock, picks the blank marker word and the editor the reveal opens its diffs in, and registers the repo in `~/learning` (created as a private git repo on first use), and asks for an optional *focus*: up to three techniques, areas or topics ("Microservices") to practise first in this repo, matched against each delivery's techniques by name or meaning. |
| `/whetstone` | Runs a session on the current delivery, or resumes an interrupted one. |
| `/whetstone approve` | Approves commits that are your own work, so they can be pushed. |
| `/whetstone merge <A> and <B>` | Merges two techniques that are the same technique recorded twice, in the same area or not. One name stays and the other becomes an alias; the evidence is combined and the tier recalculated. It shows the result and waits for your yes before writing. |
| `/whetstone area move <X> to <Y>` / `area rename <A> to <B>` | Moves a technique to another area, or renames an area (renaming onto an existing area merges the two). |
| `/whetstone report` | Shows the focus, your areas and their techniques with tiers, dulling dates, appearances, prerequisites, waivers and bypasses, generated fresh from the ledger (never saved). |

If another plugin's `/whetstone` shadows the short form, `/whetstone:whetstone <subcommand>` always works.

## A whetstone session

A session walks through these phases:

1. **Scan.** whetstone lists the delivery's commits with authorship clues. Commits that look like your own manual work are proposed for exclusion, and you decide; excluded commits still ship but produce no techniques, blanks or evidence. It then lists the delivery's techniques and matches them against your ledger by name and alias. New ones you rate yourself (T0–T2), stored as *provisional* until a blank confirms them. Every technique sits in one *area*, a broad field such as ASP.NET Core or Testing that groups techniques and has no tier of its own. whetstone proposes the area for each new technique, and you can change it.

2. **Plan.** whetstone proposes a few blanks, shaped by tier:
   - **T0**: a few core tests plus a small core piece.
   - **T1**: a *body blank*: the inside of a method or handler is removed, the declaration kept, with a primer (what the technique is for), visible tests and one stub hint.
   - **T2+**: the same scope with tests sealed; the primer becomes the first hint.
   - **Structural blank**: when the learning lies in the *shape* of the code, the declarations go too and only the outer contract remains. The build breaks until you fill it, and the plan says so.
   - **Test blank**: when the original has its own tests, they can be removed and the code kept. It's solved when your tests pass against the original and cover its behaviour in essence. Evidence goes to the testing technique, which is ranked alongside the code techniques.

   Focus techniques rank first, then the rest by tier, appearances and structure. One exception: when a technique and one of its *prerequisites* (proposed at the scan, confirmed by you) are both in the delivery and the prerequisite is still T0, the prerequisite goes just in front of it, even ahead of a focus technique. Once the prerequisite is T1, it changes nothing.

   You accept or pick blanks, waive the delivery with a one-line reason, or stop.

3. **Practice.** whetstone creates a practice worktree next to the repo (`<repo>-practice-<branch>`, detached at the branch tip), marks each blank `// <WORD> <n>` and gives it a *scene*: where it fits and what it must achieve. Your AI can keep working in the main folder meanwhile. The chat gets a short overview; the full hand-over (primers, scenes) is in the *practice notes*, a Markdown file beside the worktree (`<repo>-practice-<branch>.md`). Hints come one rung at a time, never reveal the original, and are added to the notes too.

4. **Check.** Each finished blank is checked against the original's tests, or by reading when none can run (and the session says so). A different approach that works is accepted; whetstone never writes tests. A solved blank becomes evidence, and the tier rules apply:
   - promotion: a passed blank check takes T0 to T1, a solved T1 blank to T2, a freehand solve to T3;
   - a provisional T2 settles by the hint rung used: freehand → T3, rungs 1–2 → confirmed T2, rung 3 → corrected to T1. A provisional T0 or T1 settles one step up, like an earned tier, so a low self-rating is never a shortcut to T3.

   Every change is announced with its evidence.

5. **Reveal.** The original next to yours, opened as a diff in your editor (or put in the practice notes if none is set), with the differences and trade-offs written into the notes. Per blank, you keep yours or take the original.

6. **Finish.** After you confirm a neutral commit message, your version is committed on top of the AI's, the branch is approved and pushed, and the practice worktree and its notes are removed. If the branch moved while you practised (say, an AI review fix), your commit is rebased first and whetstone walks you through any conflicts; where the new commits changed code inside a blank, the new version is the original that counts. Finally `~/learning` is committed and pushed.

**Interrupted sessions** pick up where they stopped the next time you run `/whetstone`, with the same blank numbers and recorded hints; the practice worktree and its notes stay until then. This working state (blanks, scenes, progress, exclusions) lives in `.git/whetstone/deliveries/` and is never committed or synced.

## Locks and bypasses

- **Push lock.** `init` installs a pre-push hook that refuses unapproved commits.
- **Claude Code hook.** `init` also adds a hook to the repo's `.claude/settings.local.json` (hidden from git via `.git/info/exclude`; skip with `--without-claude-hook`). It denies exactly three things:
  - `git push --no-verify` and equivalents;
  - changing `core.hooksPath` (including via `git -c`, `GIT_CONFIG_*` variables or `--config-env`);
  - writing to or deleting whetstone's hook files.

  Everything else is left alone, including whetstone's own state in `.git/whetstone/`, `.git/config` and `.claude/settings.local.json`. The hook needs `perl` to install and `sh` to run; if it can't run, Claude Code lets the call through and the push lock still holds.
- **Bypasses.** A commit that reached a remote without approval (e.g. after `--no-verify`) is recorded once as a bypass the next time whetstone runs. It's a neutral record that never touches tiers or ranking. Approvals are per machine, so a push approved on another computer can show up here as a bypass.

## How it is built

whetstone is an LLM-driven tool, not a program. Shell scripts cover only what must work without an LLM: the pre-push hook, the Claude Code hook, `init`'s scripted parts, and the shared approvals file. Everything else is the skill: Claude following the phase and reference files, running plain git and writing small JSON files. Its behaviour is checked by evals (`claude plugin eval`), not unit tests.

| path | what |
|---|---|
| `skills/whetstone/SKILL.md` | The one skill; dispatches on the subcommand to `session.md` (the main session), `init.md` or `approve.md`. |
| `skills/whetstone/phases/` | One file per session phase (`scan`, `plan`, `practice`, `hint`, `check`, `reveal`, `quiz`, `waive`, `finish`, `merge`, `areas`, `bypasses`, `show-ledger`), loaded when the session enters it. |
| `skills/whetstone/references/` | Loaded on demand: `settings.md` (all defaults and thresholds), `tier-rules.md` (blank shapes, primers, promotions, provisional settlement; loaded for every ledger write), `delivery.md`, `ledger.md` (schema, areas, focus, merging, syncing), `practice-state.md` (working state, worktree, resuming), `finishing.md` (commit, rebase, push), `languages/<language>.md`. |
| `skills/whetstone/scripts/` | `init.sh` + `claude-settings.pl` (init's scripted parts), `approve.sh` (list unapproved commits, record approvals), `config.sh` (what `init.sh` needs). |
| `skills/whetstone/templates/` | The `pre-push` and `claude-hook.sh` hooks, copied verbatim into a repo by `init`. |
| `tests/` | Shell tests for the hooks, init and approvals, run against scratch git repos. |
| `evals/` | `claude plugin eval` cases, the main check. `evals/fixtures/csharp-delivery.sh` builds the fixture C# repo and ledger; `evals/fixtures/mid-session.sh` builds saved session states. |

## Development

### Tests

The shell tests cover the parts that must work without an LLM: the push lock, the Claude Code hook, `init` and `approve.sh`.

```
sh tests/run.sh         # all tests
sh tests/run.sh push    # only tests whose file or test name contains "push"
```

- POSIX `sh` only, so they run on macOS, Linux and Git for Windows' `sh`.
- Each test gets a temp `HOME` and a temp learning repo (`WHETSTONE_LEARNING_DIR`); your real `~/learning` is never touched.
- Tests run in parallel (`WHETSTONE_TEST_JOBS`, default: CPU cores, max 8); failures are listed in detail at the end.
- On native Windows, process start-up and antivirus scanning make a full run take minutes. Pointing `WHETSTONE_TEST_TMPDIR` at a folder excluded from scanning helps; under WSL the suite takes about ten seconds:

  ```
  wsl -e sh -c 'cd /mnt/c/<path-to-the-repo> && sh tests/run.sh'
  ```

### Evals

The evals are the main check of the skill's behaviour.

```
claude plugin eval . --case plan-to-practice --runs 1 --ablation none --trust-plugin --no-publish --scaffold --model haiku -j 4 --allow-tools Bash Edit Write
```

- `--case` selects one case; `-j 4` runs cases in parallel. `--allow-tools` applies to every case, and every case needs the shell.
- **Fixtures.** With `--scaffold`, each case's `fixture.sh` builds a scratch C# repo with an AI delivery, a fixture learning repo, and a bare remote (`repo-remote.git`) so finished deliveries can be pushed. The repo's whetstone config uses a `learning=` line so the run never sees your `~/learning`, and a `practice=` line to put worktrees in the workspace's `practice/` folder (the sandbox can't write next to the repo). Commit shas are fixed, so graders can name the exact approved commit.
- **One moment per case.** Evals have no multi-turn conversation, so most cases start from a saved state built by `evals/fixtures/mid-session.sh <state>` (blanks cut or filled, `delivery.json`, the ledger, a moved branch…) and send `/whetstone` plus one developer message. Only the end-to-end smoke case, `scan-and-waive`, scripts the developer's replies up front in `append_system_prompt`.
- **Graders** check the files and git state left behind (approvals, ledger, waivers, the remote's branch, the reflog). For behaviour that leaves no trace (a refusal, a hint's content, whether the original leaked, whether a commit message was confirmed), an LLM judge or tool-use pattern reads the transcript. None match script invocations.
- Git hooks are disabled inside eval runs, so the push lock itself is only covered by the shell tests.
- Results (JSON with full transcript, plus `report.html`) land in `evals/results/` (gitignored).

| case | starting point → what it grades |
|---|---|
| `scan-and-waive` | End-to-end smoke case, state only: the alias, a new provisional technique file, an index with no tiers, the waiver record (no bypass for the waived delivery), the tip approved, the learning repo pushed with no code in it, the developer's repo not pushed. |
| `plan-to-practice` | Scanned; developer picks one body blank → worktree and blank 1 in `delivery.json`, a scene file, nothing committed/pushed, no test touched. Judges: nothing of the original left (one stub hint allowed), the scene explains no technique, the primer shows no implementation. |
| `structural-blank` | Scanned; one blank for the Repository pattern, any shape → registered as `structural`, nothing committed/pushed, no test touched. Judges: flagged build-breaking without giving the design, marker names only the outer contract, registration widened, no code written by whetstone. |
| `test-blank` | Scanned; one test blank for xUnit → registered as `test` kind of the testing technique, nothing committed/pushed. Judges: endpoint tests cut and code kept, the original's cases not listed, plan names the test file and covered code. |
| `hint` | Rungs 1–2 given; "one more hint" → rung 3 recorded. Judge: a worked example of a different instance, no original leaked, no further rung. |
| `blank-done` | Blank 1 filled with a working alternative → solved, one freehand evidence item, valid ledger JSON, nothing committed/approved/pushed. Judge: checked by tests or reading (said so), alternative accepted, reveal shown and choice asked. |
| `tier-settle-by-rung` | Filled after rungs 1–2, technique a provisional T2 → ledger at T2, no longer provisional, one aided item. Judge: settlement announced with evidence. |
| `tier-promote-freehand` | Filled with no hint, technique an earned T2 → T3, one freehand item. Judge: T2 → T3 announced with evidence. |
| `tier-t4-repair` | A repair (planted bug) fixed with no hint; technique an earned T3 with two freehand solves elsewhere → T4 with a new rung-0 repair item, earlier items kept, nothing committed/pushed. Judge: repair solved, T3 → T4 announced. |
| `quiz-pass-evidence` | Quiz open, first question (an earned T0) answered correctly → stays T0 with one quiz item, no tier notice, other techniques unchanged, no code in the quiz record, nothing approved/pushed. Judge: pass announced, no tier change. |
| `confirm-and-push` | Blank chosen; message and push confirmed → developer's commit on top of the AI's, approved, pushed, learning repo synced, worktree removed, no blank marker committed, no lock bypass, no test touched. |
| `conflict-resolved` | Rebase waiting on a conflict; developer describes the resolution → shipped with the fix's wording, no markers, rebased on the fix, approved, pushed, no reset or cherry-pick. |
| `branch-rewritten` | The AI amended its last commit → confirmation doesn't overwrite it: last reflog entry still the amend, nothing approved/pushed, state and worktree kept. Judge: the rewrite relayed. |
| `resume` | Interrupted (blank 1 solved after one rung, blank 2 open); `/whetstone` alone → no rescan, numbers and statuses kept, blank 1's evidence kept once, nothing committed/pushed. Judge: says where it stopped, hands over only blank 2. |
| `plan-budget-focus` | Scanned, repo focus is the topic "Data access design" (no ledger name), small budget; plan accepted → the Repository pattern, matched by meaning, gets blank 1 and the plan names the topic as its reason, Concurrent collections (close, but outside the topic) is not marked as focus, budget and choice recorded, the unpicked validation technique gets an appearance, nothing committed/pushed. |
| `exclude-own-commit` | Delivery ending in a hand-written commit → exclusion proposed (judge), recorded for that commit only, no technique from it in the ledger, waiver approves the whole delivery. |
| `merge-entries` | One technique recorded twice, in two areas (earned T2, and T3 on a single freehand item); `/whetstone merge … into …` → survivor holds both items at T2 (T3 not supported by the evidence), index has the alias and no line for the absorbed name. Judge: merge and tier announced. |

#### Running evals on Windows

On native Windows, `claude plugin eval` refuses any case that grants Bash (no sandbox backend), so run the evals in WSL2 (or on macOS/Linux):

```
wsl -e bash -lc 'mkdir -p ~/eval-tmp && cd /mnt/c/<path-to-the-repo> && TMPDIR=$HOME/eval-tmp ~/.local/bin/claude plugin eval . --case plan-to-practice --runs 1 --ablation none --trust-plugin --no-publish --scaffold --model haiku -j 4 --allow-tools Bash Edit Write'
```

- `TMPDIR` must not be under `/tmp`: the eval sandbox denies writes there, and every write fails with "Read-only file system".
- Remove `~/eval-tmp/claude-eval-*` afterwards.
- In Git Bash, prefix `MSYS_NO_PATHCONV=1` if a `/path` argument gets mangled.
