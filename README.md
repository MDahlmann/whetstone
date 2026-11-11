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
- `/whetstone` runs a whetstone session on the delivery (the commits since the branch's last approval, or since it split off). So far it runs the scan (the delivery's techniques, matched against your ledger by name and alias; new ones rated T0–T2 by you and stored as provisional) and then lets you waive the delivery with a one-line reason. It ends by committing and pushing `~/learning`.
- `/whetstone approve` approves commits that are your own work, so they push.

`/whetstone:whetstone <subcommand>` always works if another `/whetstone` command shadows the short form.

## Layout

| path | what |
|---|---|
| `skills/whetstone/SKILL.md` | the one skill; dispatches on the subcommand to `session.md` (the main session), `init.md`, `approve.md` |
| `skills/whetstone/phases/` | one file per phase of the main session (`scan.md`, `waive.md`, `finish.md`, more to come), loaded when the session enters it |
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

POSIX `sh` only, so they run on macOS and on Git for Windows' `sh`. Each test gets a temp `HOME` and a temp learning repo (`WHETSTONE_LEARNING_DIR`), so your real `~/learning` is never touched. `tests/eval-fixture.test.sh` builds the eval fixture and replays the scan-and-waive case through the scripts, so the fixture and the graders' expectations are checked on every machine.

### Plugin evals (seam 1)

```
claude plugin eval . --runs 1 --ablation none --trust-plugin --no-publish --scaffold                       # all cases
claude plugin eval . --case scan-and-waive --runs 1 --ablation none --trust-plugin --scaffold --allow-tools Bash
```

Each case's `fixture.sh` (run only with `--scaffold`) builds a scratch C# repo with an AI delivery and a fixture learning repo inside the eval workspace; the repo's whetstone config points at it with a `learning=` line, so the run never sees your `~/learning`. Commit shas are fixed, so graders can name the exact approved commit. Evals have no multi-turn conversation, so `scan-and-waive` gives the developer's replies up front in `append_system_prompt`.

| case | needs a shell | what it grades |
|---|---|---|
| `scan-and-waive` | yes | the alias, the new provisional technique files, an index with no tiers, the waiver record, the approval of the delivery's tip, no code in the learning repo, the learning repo pushed, scan quality (LLM judge) |
| `scan-feature-branch` | yes | the delivery on a feature branch, approved work left out, nothing written before the developer answers, the scan's question (LLM judge) |
| `scan-without-shell` | no | with no shell tool, the session says it needs Bash and stops |
| `unknown-subcommand` | no | an unknown subcommand lists the real ones |

On native Windows, `claude plugin eval` refuses any case that grants Bash (there is no sandbox backend), so the two shell cases can only run on macOS, Linux or a WSL2 distro. `--allow-tools Bash` applies to every case, so run the shell cases with `--case`. From PowerShell, put Git's `bash` first on `PATH` (`$env:PATH = "C:\Program Files\Git\bin;" + $env:PATH`), or the scaffolds hit WSL's `bash`. Git hooks are disabled inside eval runs, so the push lock itself is only tested in seam 2.
