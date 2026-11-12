# Phase: bypass detection

A **bypass** is a commit that reached a remote without an approval. This check runs at the start of every subcommand that works in an enabled repo (`init` and an unknown subcommand excepted; a repo without `<common>/whetstone/config` is skipped silently). Never mention it unless it records something. It records neutrally, once per commit, never asks why, and never changes a tier, the ranking or any technique file (ADR-0003). Approvals are per machine, so a push from a second computer that approved there can show up as a bypass here; it is only a neutral record and never affects tiers.

1. **Update the remote branches** (read-only; a failure, such as being offline, is fine: use what is known): `git fetch -q --all`.
2. **Which commits count.** Commits reachable from any remote-tracking branch and not covered by an approval, that
   - were committed by the developer's identity (the commit's committer email equals `git config user.email`; this leaves out teammates' commits and a hosting site's merge commits), and
   - are dated on or after the day the repo was enabled (`enabled` in `<learning>/repos/<repo>.json`; commits older than whetstone are never bypasses).

   Find the approved shas `A`: `awk '{print $2}' "<common>/whetstone/approvals" | git cat-file --batch-check` (`settings.md` gives `<common>`). Drop any whose line ends in `missing` (a rebase orphaned it; the push lock ignores it too); the rest are `A`. With no approvals file, `A` is empty. Then, with `E` the email and `D` the enabled date:
   ```
   git log --remotes --since="<D>" --committer="<E>" --format=%H --not <A...>
   ```
   (leave `--not` out when `A` is empty). Each line is a full sha. Skip any sha that already appears in `<learning>/waivers-and-bypasses.jsonl` (`grep -F <sha>`): it was recorded before, here or on another machine.
3. **No commits left: stop.** Otherwise append **one** line for the whole set to `<learning>/waivers-and-bypasses.jsonl`, in the format `ledger.md` shows (if the learning repo doesn't exist, skip).
4. **Say it once, neutrally**, in one line: `Recorded: <n> commit(s) reached origin/main without an approval (a bypass).` No question, no comment on why, no advice.
5. **Sync** the learning repo as `ledger.md` "Syncing" says, with the message `Whetstone session: <repo name> bypass`. Then go on with the subcommand.

Commits approved by `approve` or a waiver are covered by their approval and never match. A bypass is a fact about the remote only: leave the delivery, the plan and the ledger as they are.
