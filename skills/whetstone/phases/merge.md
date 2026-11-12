# Phase: merge

Merges two ledger entries that are one technique recorded twice. Started by the developer's message (`/whetstone merge <A> and <B>`, or the same asked in any session), never on whetstone's own initiative. Read `${CLAUDE_SKILL_DIR}/references/ledger.md` ("Sub-techniques", "Merging two entries") and `${CLAUDE_SKILL_DIR}/references/tier-rules.md` (section 8) first. It needs only the learning repo, not a delivery.

1. **Find both entries** by name or alias (slug match, `ledger.md`). If either is unknown, say which and stop. Refuse, naming the reason, when:
   - they are the same entry;
   - either has sub-techniques (merge at the sub-technique level, or ask the developer to say how they want it);
   - one is a sub-technique and the other is not;
   - the two sub-techniques have different parents.
2. **Settle the survivor.** Unless the developer already named which name stays, ask; the other name becomes an alias. Read both files (and the parent's file for sub-techniques).
3. **Show what the merge does**, then ask for a yes: the survivor's name, the evidence items combined (count by kind, duplicates counted once), and the tier you will write by the rules (section 8: the supported tier, whether the higher tier is kept), provisional or not. Stop and wait for the yes before writing.
4. **Write it** as `ledger.md` "Merging two entries" says, with the Edit and Write tools, and tell the developer the notice of section 8. Both the index and the files must agree afterwards: one line for the survivor with the alias added, none for the absorbed entry.
5. **Sync** the learning repo as `ledger.md` "Syncing" says, with the delivery id replaced by `merge`: `Whetstone session: <repo name> merge`. In a repo without whetstone, use the folder name of the working directory.
