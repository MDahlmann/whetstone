# whetstone

A Claude Code plugin that keeps your own coding skills sharp while an AI writes most of your code. After your AI commits a delivery, and before it is pushed, whetstone cuts blanks for you to fill, quizzes you on the rest, and records the evidence in your private `~/learning` ledger. The domain language is in [GLOSSARY.md](GLOSSARY.md) and the decisions in [docs/adr/](docs/adr/).

## Install (local)

```
claude --plugin-dir /path/to/whetstone          # one session
claude plugin marketplace add /path/to/whetstone # persistent
claude plugin install whetstone@whetstone-dev
```

## Use

- `/whetstone init` enables the current repo: installs the pre-push hook (the push lock), sets the blank marker word, and records the repo in `~/learning` (created as a private git repo the first time). It also adds a Claude Code hook to the repo's `.claude/settings.local.json` (hidden from git through `.git/info/exclude`; skip it with `--without-claude-hook`) that stops the AI from pushing with `--no-verify`, changing `core.hooksPath`, or editing or deleting whetstone's hooks. The hook needs `perl` to install and `sh` to run; if it can't run, Claude Code lets the call through and the push lock still holds.
- `/whetstone` runs a whetstone session on the delivery (the commits since the branch's last approval, or since it split off):
  - **scan**: the delivery's commits with authorship clues (author, co-authors); commits that look like your own manual work are proposed for exclusion, and you decide (excluded commits still ship with the delivery, but produce no techniques, blanks, evidence or appearances); then the delivery's techniques, matched against your ledger by name and alias; new ones rated T0–T2 by you and stored as provisional;
  - **plan**: a few body blanks (the inside of a method or handler removed, its declaration kept, so the code still compiles), which you accept or pick; or you waive the delivery with a one-line reason, or stop;
  - **practice**: a practice worktree next to the repo (`<repo>-practice-<branch>`, a detached HEAD at the branch tip, never under `~/learning`), with each blank marked `// <WORD> <n>` and given a scene; your AI can keep working in the main folder meanwhile;
  - **check**: each blank you finish is checked against the original's tests (or, where none can run, by reading, and the session says so); a different approach that works is accepted; whetstone never writes tests; a solved blank is recorded as evidence in the ledger;
  - **reveal**: the original next to yours, with the differences and trade-offs; per blank you keep yours or take the original;
  - **finish**: after you confirm a neutral commit message, your version is committed on top of the AI's commit, the branch is approved and pushed, and the practice worktree is removed. If the branch moved while you practised (say, an AI review fix), your commit is rebased onto the new commits first, and whetstone walks you through any conflict: where the new commits changed code inside a blank, the new version is the original that counts. Then `~/learning` is committed and pushed.

  The delivery's working state (blank numbers, scenes, progress, excluded commits) lives in the repo's `.git/whetstone/deliveries/`, never committed or synced. An interrupted session (stopped, or cut off) resumes where it stopped the next time you run `/whetstone`, with the same blank numbers and recorded rungs; the practice worktree stays until then.
- `/whetstone approve` approves commits that are your own work, so they push.

`/whetstone:whetstone <subcommand>` always works if another `/whetstone` command shadows the short form.

## Layout

| path | what |
|---|---|
| `skills/whetstone/SKILL.md` | the one skill; dispatches on the subcommand to `session.md` (the main session), `init.md`, `approve.md` |
| `skills/whetstone/phases/` | one file per phase of the main session (`scan.md`, `plan.md`, `practice.md`, `check.md`, `reveal.md`, `waive.md`, `finish.md`; the quiz comes later), loaded when the session enters it |
| `skills/whetstone/references/` | loaded on demand: `ledger.md` (the ledger's schema) and `languages/<language>.md` (only `csharp.md` so far) |
| `skills/whetstone/scripts/` | the scripted parts the skill runs with `sh`; `config.sh` holds every default and threshold, `common.sh` the shared helpers |
| `skills/whetstone/templates/` | hook templates (`pre-push`, `claude-hook.sh`), copied verbatim into a repo by `init` |
| `tests/` | seam 2: shell tests against scratch git repos |
| `evals/` | seam 1: `claude plugin eval` cases; `evals/fixtures/csharp-delivery.sh` builds the fixture C# repo and fixture ledger |

## Tests

```
sh tests/run.sh            # all tests
sh tests/run.sh push       # only tests whose file or test name contains "push"
```

Tests run several at a time (`WHETSTONE_TEST_JOBS`, default the number of CPU cores, at most 8); failures are listed with their details at the end. On Windows every program start is slow and antivirus scans each new file, so a full run takes many minutes there. Pointing `WHETSTONE_TEST_TMPDIR` at a folder excluded from antivirus scanning makes it much faster.

POSIX `sh` only, so they run on macOS and on Git for Windows' `sh`. Each test gets a temp `HOME` and a temp learning repo (`WHETSTONE_LEARNING_DIR`), so your real `~/learning` is never touched. `tests/eval-fixture.test.sh` and `tests/eval-robust.test.sh` build the eval fixtures and replay the scan-and-waive, practice-loop, hint-ladder, exclude-own-commit, moved-branch and resume cases through the scripts, checking the state graders' patterns against what's left behind, so the fixture and the graders' expectations are checked on every machine. With `WHETSTONE_DOTNET_TESTS=1` (and the .NET 10 SDK), the practice-loop replay also builds the cut and runs the fixture's tests against the blank and against the developer's answer:

```
WHETSTONE_DOTNET_TESTS=1 sh tests/run.sh practice_loop
```

### Plugin evals (seam 1)

```
claude plugin eval . --runs 1 --ablation none --trust-plugin --no-publish --scaffold                       # all cases
claude plugin eval . --case scan-and-waive --runs 1 --ablation none --trust-plugin --scaffold --allow-tools Bash
claude plugin eval . --case practice-loop --runs 1 --ablation none --trust-plugin --scaffold --allow-tools Bash Edit Write
claude plugin eval . --case hint-ladder --runs 1 --ablation none --trust-plugin --scaffold --allow-tools Bash Edit Write
```

Each case's `fixture.sh` (run only with `--scaffold`) builds a scratch C# repo with an AI delivery and a fixture learning repo inside the eval workspace; the repo's whetstone config points at it with a `learning=` line, so the run never sees your `~/learning`; a `practice=` line puts practice worktrees in the workspace's `practice/` folder, because the sandbox can't write next to it. The repo also gets a bare remote (`repo-remote.git`) holding the scaffold, so a finished delivery can be pushed. Commit shas are fixed, so graders can name the exact approved commit. Evals have no multi-turn conversation, so `scan-and-waive`, `practice-loop` and `hint-ladder` give the developer's replies up front in `append_system_prompt`.

| case | needs a shell | what it grades |
|---|---|---|
| `scan-and-waive` | yes | the alias, the new provisional technique files, an index with no tiers, the waiver record, the approval of the delivery's tip, no code in the learning repo, the learning repo pushed, scan quality (LLM judge) |
| `practice-loop` | yes | the whole loop on one body blank, with the developer's prepared alternative: the developer's commit on top of the AI's, its approval, the push (after the commit, never with a raw `git push`), the worktree removed, freehand evidence with no code, no test edited or created; LLM judges for blanks not leaking the original, scenes not explaining the technique, and the check, reveal and confirmation |
| `hint-ladder` | yes | the practice-loop fixture with three hint requests on blank 1: aided evidence at rung 3; LLM judges for one rung per request, in order and only when asked, and no rung revealing the original |
| `scan-feature-branch` | yes | the delivery on a feature branch, approved work left out, nothing written before the developer answers, the scan's question (LLM judge) |
| `exclude-own-commit` | yes | a delivery ending in the developer's hand-written commit: the scan's authorship clues and its proposal to exclude it, the exclusion recorded for that commit only, no technique from it in the ledger, the waiver approving the whole delivery (LLM judge for the proposal) |
| `moved-branch` | yes | the practice loop while the developer's AI lands a review fix inside the blank: the rebase onto the fix, the guided conflict, the developer's resolution shipped with the new wording, approval and push, no raw git push or rebase (LLM judge for the guidance) |
| `resume` | yes | an interrupted session (blank 1 solved after one hint rung, blank 2 open): no new scan or blank registration, blank 2 solved by its number, blank 1's aided evidence kept once, the delivery finished and pushed (LLM judge for the resume) |
| `scan-without-shell` | no | with no shell tool, the session says it needs Bash and stops |
| `unknown-subcommand` | no | an unknown subcommand lists the real ones |

On native Windows, `claude plugin eval` refuses any case that grants Bash (there is no sandbox backend), so the shell cases can only run on macOS, Linux or a WSL2 distro. `--allow-tools Bash` applies to every case, so run the shell cases with `--case`. From PowerShell, put Git's `bash` first on `PATH` (`$env:PATH = "C:\Program Files\Git\bin;" + $env:PATH`), or the scaffolds hit WSL's `bash`. Git hooks are disabled inside eval runs, so the push lock itself is only tested in seam 2.
