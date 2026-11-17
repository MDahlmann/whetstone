# /whetstone init

Enables whetstone in the current repo. Every step is safe to repeat.

1. **Marker word.** Ask the developer which word blank markers should use in this repo, offering the default `DEFAULT_MARKER` from `${CLAUDE_SKILL_DIR}/scripts/config.sh` (`WHETSTONE`). It must be one word of letters, digits or underscores.

   **Diff editor.** In the same message, ask which editor the reveal should open its diffs in (the original next to their version). Offer the ones found on PATH (`command -v`), with the command each takes, the first found as the suggestion:
   - VS Code: `code --diff`
   - Cursor: `cursor --diff`
   - JetBrains Rider: `rider diff`
   - IntelliJ IDEA: `idea diff`
   - none: the reveal puts both versions in the practice notes instead

   Any other command that opens a diff of two file paths given after it works too. On a repeat run, show the current one (the `diff=` line of `<common>/whetstone/config`) and keep it unless they change it (leave `--diff` out to keep it).

2. **Run the script** from the repo root with the Bash tool:

   ```
   sh "${CLAUDE_SKILL_DIR}/scripts/init.sh" --marker <WORD> --diff "<command, or none>"
   ```

3. **Act on the exit status:**
   - `0`: done; go to step 4.
   - `3`: `core.hooksPath` is set, so the repo's hooks are managed by a committed tool such as Husky, and nothing was changed. Explain that the push lock can't be installed without touching files the team shares, and ask whether to enable whetstone without the lock. If they agree, run the same command with `--without-lock` added. Leave `core.hooksPath` and every team file as they are.
   - `4`: something is in the way (an existing pre-push hook whetstone didn't install, a learning folder that isn't a git repo, a `.claude/settings.local.json` that isn't valid JSON, or no `perl`). Relay the message and stop; the developer fixes the files. If the message offers `--without-claude-hook` and the developer chooses it, re-run with that added.
   - `2`: the marker word or the diff command was rejected. Ask again.

4. **Focus (optional).** Ask whether there is anything they already know they want to practise in this repo: up to the focus limit of `settings.md`, each a technique, an area or a topic the ledger doesn't have yet (such as "Microservices"). An empty answer means no focus. Write it as the `focus` field of `<learning>/repos/<repo name>.json` (the name init.sh's "Enabled repos" line gives), as `${CLAUDE_SKILL_DIR}/references/ledger.md` ("focus") says, then sync as its "Syncing" says, with `init` in place of the delivery id. On a repeat run, show the current focus and keep it unless they change it. Nothing goes into the ledger.

5. **Tell the developer** what happens now: the AI can commit freely, but a push of commits without an approval is refused with a reminder. A Claude Code hook, kept in this repo's uncommitted `.claude/settings.local.json`, also stops the AI from pushing with `--no-verify`, changing `core.hooksPath` or touching whetstone's hooks. Claude Code may only pick it up after a restart (check `/hooks`). They run `/whetstone` to practise a delivery, or `/whetstone approve` for their own work. Mention that the learning repo (`~/learning`) is private and local until they add their own remote.
