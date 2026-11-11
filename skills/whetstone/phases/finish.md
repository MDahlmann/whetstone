# Phase: finish

Ends every session that got past the scan's first step.

1. **Sync the learning repo**: commit whatever this session recorded in it (ledger entries, aliases, a waiver) and push it to the developer's private remote.

   ```
   sh "${CLAUDE_SKILL_DIR}/scripts/sync.sh" "Whetstone session: <repo name> <delivery id>"
   ```

   The repo name is the repo's folder name and the delivery id is the one `delivery.sh show` printed. The message holds nothing else: no code, no technique details.

   - Exit `0`: relay its lines in plain words. If it says there is no remote yet, mention once that the developer can add their own private remote to sync the ledger between machines.
   - Exit `5`: the session is committed locally but the push failed. Relay the reason; it will be pushed after the next session. Don't try to fix the remote yourself.
   - Exit `4`: relay the message.

2. **Say what happens next** in one line: after a waiver, the developer can push; if they stopped, the push lock keeps refusing the delivery until they run `/whetstone` again.
