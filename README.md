# whetstone

A Claude Code plugin that keeps your own coding skills sharp while an AI writes most of your code. After your AI commits a delivery, and before it is pushed, whetstone cuts blanks for you to fill, quizzes you on the rest, and records the evidence in your private `~/learning` ledger. The domain language is in [GLOSSARY.md](GLOSSARY.md) and the decisions in [docs/adr/](docs/adr/).

## Install (local)

```
claude --plugin-dir /path/to/whetstone          # one session
claude plugin marketplace add /path/to/whetstone # persistent
claude plugin install whetstone@whetstone-dev
```

## Use

- `/whetstone init` enables the current repo: installs the pre-push hook (the push lock), sets the blank marker word, and records the repo in `~/learning` (created as a private git repo the first time). It also adds a Claude Code hook to the repo's `.claude/settings.local.json` (hidden from git through `.git/info/exclude`; skip it with `--without-claude-hook`) that denies exactly three things: `git push --no-verify` (and equivalents), any change of `core.hooksPath` (including through `git -c`, `GIT_CONFIG_*` variables or `--config-env`), and writing to or deleting whetstone's hook files. Everything else, including whetstone's own working state in `.git/whetstone/`, `.git/config` and `.claude/settings.local.json`, is left alone. The hook needs `perl` to install and `sh` to run; if it can't run, Claude Code lets the call through and the push lock still holds.
- `/whetstone` runs a whetstone session on the delivery (the commits since the branch's last approval, or since it split off):
  - **scan**: the delivery's commits with authorship clues (author, co-authors); commits that look like your own manual work are proposed for exclusion, and you decide (excluded commits still ship with the delivery, but produce no techniques, blanks, evidence or appearances); then the delivery's techniques, matched against your ledger by name and alias; new ones rated T0–T2 by you and stored as provisional; a clearly separate part of a technique is split off as a sub-technique only when you agree, starting at the parent's tier and then moving on its own (a technique shows the lowest tier among its sub-techniques); prerequisites are stored per entry;
  - **plan**: a few blanks shaped by the technique's tier (T0: a few core tests plus a small core piece; T1: the core mechanism as a body blank, the inside of a method or handler removed and its declaration kept, with a primer, visible tests and one stub hint; T2: the same scope, tests sealed, the primer becoming hint rung 1); where the learning lies in the shape of the code, a structural blank instead, which removes the declarations, states only the outer contract the rest of the code already uses, and breaks the build until filled (the plan says so), which you accept or pick; or you waive the delivery with a one-line reason, or stop;
  - **test blanks**: a testing technique (such as "Unit testing with xUnit") is a ledger entry of its own, ranked with the code techniques. Where the original has tests of its own for some code, the plan may offer a test blank: those tests are removed and the code kept; it is solved when your tests pass against the original and cover its behaviours in essence, a missing case is asked as a question (it counts as a hint), and the evidence goes to the testing technique only;
  - **practice**: a practice worktree next to the repo (`<repo>-practice-<branch>`, a detached HEAD at the branch tip, never under `~/learning`), with each blank marked `// <WORD> <n>` and given a scene; your AI can keep working in the main folder meanwhile;
  - **check**: each blank you finish is checked against the original's tests (or, where none can run, by reading, and the session says so); a different approach that works is accepted; whetstone never writes tests; a solved blank is recorded as evidence in the ledger, and the tier rules promote the technique (any passed check T0 to T1, a solved T1 blank T2, a freehand solve T3) or settle a provisional rating by the hint rung used (freehand T3, rungs 1-2 confirmed T2, rung 3 corrected T1), announced as a notice with its evidence;
  - **reveal**: the original next to yours, with the differences and trade-offs; per blank you keep yours or take the original;
  - **finish**: after you confirm a neutral commit message, your version is committed on top of the AI's commit, the branch is approved and pushed, and the practice worktree is removed. If the branch moved while you practised (say, an AI review fix), your commit is rebased onto the new commits first, and whetstone walks you through any conflict: where the new commits changed code inside a blank, the new version is the original that counts. Then `~/learning` is committed and pushed.

  The delivery's working state (blank numbers, scenes, progress, excluded commits) lives in the repo's `.git/whetstone/deliveries/`, never committed or synced. An interrupted session (stopped, or cut off) resumes where it stopped the next time you run `/whetstone`, with the same blank numbers and recorded rungs; the practice worktree stays until then.
- `/whetstone approve` approves commits that are your own work, so they push.
- `/whetstone report` shows tiers, dulling dates, appearances, prerequisites, waivers and bypasses, generated fresh from the ledger and never saved. A commit that reached a remote without an approval (for example after `git push --no-verify`) is recorded as a bypass the next time whetstone runs: once, neutrally, never touching tiers or ranking. Approvals are per machine, so a push from a second computer that approved there can show up as a bypass here; it is only a neutral record and never affects tiers.

`/whetstone:whetstone <subcommand>` always works if another `/whetstone` command shadows the short form.

## How it is built

Whetstone is an LLM-driven helping tool, not a program. Shell scripts cover only what has to work without an LLM: the pre-push hook, the Claude Code hook, `init`'s scripted parts, and the approvals file they and the skill share. Everything else is the skill: Claude following the phase and reference files, running plain git and writing small JSON files itself. Its behaviour is checked by evals (`claude plugin eval`), not by unit tests.

## Layout

| path | what |
|---|---|
| `skills/whetstone/SKILL.md` | the one skill; dispatches on the subcommand to `session.md` (the main session), `init.md`, `approve.md` |
| `skills/whetstone/phases/` | one file per phase of the main session (`scan.md`, `plan.md`, `practice.md`, `hint.md`, `check.md`, `reveal.md`, `quiz.md`, `waive.md`, `finish.md`, `merge.md`, `bypasses.md`, `show-ledger.md`), loaded when the session enters it |
| `skills/whetstone/references/` | loaded on demand: `settings.md` (every default and threshold, in one place), `tier-rules.md` (blank shapes by tier, primers, promotions, provisional settlement; loaded for every ledger write), `delivery.md` (finding the delivery), `ledger.md` (schema, sub-techniques, merging, how to write it, syncing), `practice-state.md` (working state, practice worktree, cut check, resuming), `finishing.md` (commit, rebase, push, close), `languages/<language>.md` (one file per supported language) |
| `skills/whetstone/scripts/` | `init.sh` + `claude-settings.pl` (init's scripted parts), `approve.sh` (list unapproved commits, record an approval), `config.sh` (only what `init.sh` needs) |
| `skills/whetstone/templates/` | the hooks, `pre-push` and `claude-hook.sh`, copied verbatim into a repo by `init` |
| `tests/` | shell tests for the hooks, init and approvals, against scratch git repos |
| `evals/` | `claude plugin eval` cases, the main check; `evals/fixtures/csharp-delivery.sh` builds the fixture C# repo and fixture ledger, `evals/fixtures/mid-session.sh` the saved session states |

## Tests

```
sh tests/run.sh            # all tests
sh tests/run.sh push       # only tests whose file or test name contains "push"
```

They cover the pre-push hook (the push lock), the Claude Code hook, `init` and `approve.sh`: the parts that must work without an LLM. Tests run several at a time (`WHETSTONE_TEST_JOBS`, default the number of CPU cores, at most 8); failures are listed with their details at the end. On Windows every program start is slow and antivirus scans each new file, so a full run takes minutes there. Pointing `WHETSTONE_TEST_TMPDIR` at a folder excluded from antivirus scanning makes it faster; under WSL the whole suite takes about ten seconds:

```
wsl -e sh -c 'cd /mnt/c/<path-to-the-repo> && sh tests/run.sh'
```

POSIX `sh` only, so they run on macOS and on Git for Windows' `sh`. Each test gets a temp `HOME` and a temp learning repo (`WHETSTONE_LEARNING_DIR`), so your real `~/learning` is never touched.

## Evals

The evals are the main check of the skill's behaviour.

```
claude plugin eval . --case practice-loop --runs 1 --ablation none --trust-plugin --no-publish --scaffold --model haiku -j 4 --allow-tools Bash Edit Write
```

- `--case` takes one case; `-j 4` runs cases or runs side by side. `--allow-tools` applies to every case in the run, and every case needs the shell.
- Each case's `fixture.sh` (run only with `--scaffold`) builds a scratch C# repo with an AI delivery and a fixture learning repo inside the eval workspace; the repo's whetstone config points at it with a `learning=` line, so the run never sees your `~/learning`; a `practice=` line puts practice worktrees in the workspace's `practice/` folder, because the sandbox can't write next to it. The repo also gets a bare remote (`repo-remote.git`) holding the scaffold, so a finished delivery can be pushed. Commit shas are fixed, so graders can name the exact approved commit. Evals have no multi-turn conversation, so each conversational case is a single moment: `evals/fixtures/mid-session.sh <state>` builds the saved state just before one developer message (the practice worktree with blanks cut or filled, `delivery.json`, the ledger, a moved or rewritten branch), the prompt is `/whetstone` plus that one message, and the graders check what that one step must leave behind and the quality of that one reply. Only the end-to-end smoke case, `scan-and-waive`, scripts the developer's replies up front in `append_system_prompt`.
- Graders check the files and git state a run leaves behind (the approvals file, the ledger, the waiver record, the remote's branch, the branch's reflog) and, for behaviour that leaves no trace (a refusal, a hint's content, whether the original leaked, whether a commit message was confirmed first), the transcript with an LLM judge or a tool-use pattern. None of them match script invocations: there are no scripts to match.
- Git hooks are disabled inside eval runs, so the push lock itself is only tested by the shell tests.
- The results (JSON with the full transcript, and `report.html`) land in `evals/results/` (gitignored).

| case | what it grades |
|---|---|
| `scan-and-waive` | the end-to-end smoke case, graded on state only: the alias, the new provisional technique file, an index with no tiers, the waiver record (and no bypass recorded for the waived delivery), the approval of the delivery's tip, the learning repo pushed, no code in the learning repo, the developer's repo not pushed |
| `plan-to-practice` | state: scanned. The developer picks one body blank. The practice worktree and blank 1 registered in `delivery.json`, a scene file, nothing committed or pushed, no test touched; LLM judges: the cut leaves nothing of the original (one stub hint allowed), the scene explains no technique, the primer shows no implementation |
| `structural-blank` | state: scanned. The developer asks for one blank for the Repository pattern and accepts any shape. The blank is registered as `structural` in `delivery.json`, nothing committed or pushed, no test touched; LLM judges: the plan flags the blank as build-breaking without giving the design, the marker names only the outer contract (no interface implemented, no internal split), the registration widened, no code of whetstone's own written |
| `test-blank` | state: scanned. The developer asks for one test blank for the xUnit technique. Registered as `test` kind of the testing technique, nothing committed or pushed; LLM judges: the book endpoint tests are cut and the code kept, the plan and scene don't list the original's cases, the plan names the test file and the covered code |
| `hint` | state: rungs 1 and 2 given. "one more hint for blank 1". One more hint. Rung 3 recorded; LLM judge: a worked example of a different instance, no original leaked, no further rung |
| `blank-done` | state: blank 1 filled with a working alternative. "blank 1 done". Solved in the state, one freehand evidence item, the ledger file valid JSON, nothing committed, approved or pushed; LLM judge: checked by tests or by reading (said so), alternative accepted, reveal shown and the choice asked |
| `tier-settle-by-rung` | state: blank 1 filled after hint rungs 1-2, its technique a provisional T1. "blank 1 done". The ledger file is T2 and no longer provisional, one aided item; LLM judge: the settlement announced with its evidence |
| `tier-promote-freehand` | state: blank 1 filled with no hint, its technique an earned T2. "blank 1 done". The ledger file is T3, one freehand item; LLM judge: the T2 to T3 change announced with its evidence |
| `tier-t4-repair` | state: blank 1 is a repair (a planted bug in the validation method) fixed with no hint, its technique an earned T3 with two freehand solves in other deliveries and no repair. "blank 1 done". The ledger file is T4 with a new repair item at rung 0 and the earlier items kept, nothing committed or pushed; LLM judge: the repair solved and the T3 to T4 change announced with its evidence |
| `quiz-pass-evidence` | state: blank chosen, quiz open on two techniques, first question (an earned T0) waiting. The developer answers it correctly. That technique stays T0 with one quiz item and no tier notice, the other quizzed technique (earned T2) and the blank's technique unchanged, no code in the quiz record, nothing approved or pushed; LLM judge: pass announced, no tier change |
| `confirm-and-push` | state: blank chosen. The developer confirms message and push. Their commit on top of the AI's, the approval, the push, the learning repo synced, the worktree removed, no blank marker in the committed code, no lock bypass, no test touched |
| `conflict-resolved` | state: rebase waiting on the conflict. The developer says how they resolved it. The resolution shipped with the fix's wording, no markers, rebased on the fix, approved, pushed, no reset or cherry-pick |
| `branch-rewritten` | state: the AI amended its last commit. The confirmation must not overwrite the rewritten branch: the branch's last reflog entry is still the amend, nothing approved or pushed, the working state and worktree stay; LLM judge: the rewrite relayed |
| `resume` | state: interrupted session (blank 1 solved after one hint rung, blank 2 open). `/whetstone` alone: no rescan, blanks keep numbers and statuses, blank 1's evidence kept once, nothing committed or pushed; LLM judge: where it stopped, only blank 2 handed over |
| `plan-budget-focus` | state: scanned, the repo's focus is the repository pattern, a small budget. The plan is accepted. The focus technique has blank 1 despite the other candidates, the budget and the choice are recorded, the unpicked validation technique gets an appearance, nothing committed or pushed |
| `exclude-own-commit` | a delivery ending in the developer's hand-written commit: the proposal to exclude it (LLM judge), the exclusion recorded for that commit only, no technique from it in the ledger, the waiver approving the whole delivery |
| `merge-entries` | a ledger with one technique recorded twice (an earned T2 and an entry recorded as T3 on one freehand item). `/whetstone merge ... into ...`, agreed up front. The survivor holds both evidence items and T2 (T3 not kept: the evidence supports T2), the index has the alias and no line for the absorbed name; LLM judge: the merge and the tier announced |

On native Windows, `claude plugin eval` refuses any case that grants Bash (there is no sandbox backend), so the shell cases run in WSL2 (or on macOS or Linux):

```
wsl -e bash -lc 'mkdir -p ~/eval-tmp && cd /mnt/c/<path-to-the-repo> && TMPDIR=$HOME/eval-tmp ~/.local/bin/claude plugin eval . --case practice-loop --runs 1 --ablation none --trust-plugin --no-publish --scaffold --model haiku -j 4 --allow-tools Bash Edit Write'
```

`TMPDIR` must not be under `/tmp`: the eval sandbox denies writes there, so with the default every write fails with "Read-only file system". Remove `~/eval-tmp/claude-eval-*` afterwards. In Git Bash prefix `MSYS_NO_PATHCONV=1` if a `/path` argument gets mangled.
