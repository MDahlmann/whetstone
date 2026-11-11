# /whetstone init

Enables whetstone in the current repo. Every step is safe to repeat.

1. **Marker word.** Ask the developer which word blank markers should use in this repo, offering the default `DEFAULT_MARKER` from `${CLAUDE_SKILL_DIR}/scripts/config.sh` (`WHETSTONE`). It must be one word of letters, digits or underscores.

2. **Run the script** from the repo root with the Bash tool:

   ```
   sh "${CLAUDE_SKILL_DIR}/scripts/init.sh" --marker <WORD>
   ```

3. **Act on the exit status:**
   - `0`: done. Relay the script's lines to the developer in plain words.
   - `3`: `core.hooksPath` is set, so the repo's hooks are managed by a committed tool such as Husky. Nothing was changed. Explain that the push lock can't be installed without touching files the team shares, and ask whether to enable whetstone without the lock. If they agree, run the same command with `--without-lock` added. Never change `core.hooksPath` or any team file.
   - `4`: something is in the way (an existing pre-push hook whetstone didn't install, a learning folder that isn't a git repo, a `.claude/settings.local.json` that isn't valid JSON, or no `perl`). Relay the message and stop. Don't move, merge or fix files yourself. If the message offers `--without-claude-hook` and the developer chooses it, re-run with that added.
   - `2`: the marker word was rejected. Ask again.

4. **Tell the developer** what happens now: the AI can commit freely, but a push of commits without an approval is refused with a reminder. A Claude Code hook, kept in this repo's uncommitted `.claude/settings.local.json`, also stops the AI from pushing with `--no-verify`, changing `core.hooksPath` or touching whetstone's hooks. Claude Code may only pick it up after a restart (check `/hooks`). They run `/whetstone` to practise a delivery, or `/whetstone approve` for their own work. Mention that the learning repo (`~/learning`) is private and local until they add their own remote.
