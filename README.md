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
- `/whetstone approve` approves commits that are your own work, so they push.

`/whetstone:whetstone <subcommand>` always works if another `/whetstone` command shadows the short form.

## Layout

| path | what |
|---|---|
| `skills/whetstone/SKILL.md` | the one skill; dispatches on the subcommand to `init.md`, `approve.md`, ... |
| `skills/whetstone/scripts/` | the scripted parts the skill runs with `sh`; `config.sh` holds every default and threshold |
| `skills/whetstone/templates/` | hook templates (`pre-push`, `claude-hook.sh`), copied verbatim into a repo by `init` |
| `tests/` | shell tests against scratch git repos |

## Tests

```
sh tests/run.sh            # all tests
sh tests/run.sh push       # only tests whose name contains "push"
```

POSIX `sh` only, so they run on macOS and on Git for Windows' `sh`. Each test gets a temp `HOME` and a temp learning repo (`WHETSTONE_LEARNING_DIR`), so your real `~/learning` is never touched.
