# Phase: merge

Merges two ledger techniques that are one technique recorded twice, in the same area or not. Started by the developer's message (`/whetstone merge <A> and <B>`, or the same asked in any session), never on whetstone's own initiative. Read `${CLAUDE_SKILL_DIR}/references/ledger.md` ("Areas", "Merging two techniques", "focus") and `${CLAUDE_SKILL_DIR}/references/tier-rules.md` (section 8) first. It needs only the learning repo, not a delivery.

1. **Find both techniques** by name or alias (slug match, `ledger.md`). If either is unknown, or names an area rather than a technique, say which and stop (areas are renamed with `/whetstone area`). If both are the same technique, say so and stop.
2. **Settle the survivor.** Unless the developer already named which name stays, ask; the other name becomes an alias, and the merged technique stays in the survivor's area. Read both files.
3. **Show what the merge does**, then ask for a yes: the survivor's name and area, the evidence items combined (count by kind, duplicates counted once), and the tier you will write by the rules (section 8: the supported tier, whether the higher tier is kept), provisional or not. Stop and wait for the yes before writing.
4. **Write it** as `ledger.md` "Merging two techniques" says, with the Edit and Write tools, and tell the developer the notice of section 8, followed by any focus changes. Both the index and the files must agree afterwards: one line for the survivor with the alias added, none for the absorbed technique, and no empty area folder.
5. **Sync** the learning repo as `ledger.md` "Syncing" says, with the delivery id replaced by `merge`: `Whetstone session: <repo name> merge`. In a repo without whetstone, use the folder name of the working directory.
