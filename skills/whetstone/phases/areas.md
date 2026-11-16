# Phase: areas

Moves a technique to another area, or renames an area. Started by the developer's message (`/whetstone area move <X> to <Y>` or `/whetstone area rename <A> to <B>`), never on whetstone's own initiative. Read `${CLAUDE_SKILL_DIR}/references/ledger.md` ("Names and slugs", "Areas", "focus") first. It needs only the learning repo, not a delivery.

1. **Find the names.** For a move, X is a technique (by name or alias, slug match) and Y an area name; for a rename, A is an existing area (slug match on the index's `area` values). If X or A is unknown, say so and stop. If Y or B is not an existing area, it is a new one: check it against the slug space (`ledger.md`) and the name rules, and on a clash say why and stop. A move to the area X is already in changes nothing: say so and stop.
2. **Write it** as `ledger.md` "Areas" says, with the Edit tool and `mv` (Bash). Afterwards the index and the folders agree: every technique's file is in the folder of the area its index line names, and no area folder is empty.
3. **For a rename, update the focus** as `ledger.md` ("focus", "Setting it") says.
4. **Tell the developer** in one notice: `Moved: <X> from <old area> to <Y>` or `Renamed area: <A> -> <B>` (add `, merged with the existing <B>` when B existed), followed by any focus changes.
5. **Sync** the learning repo as `ledger.md` "Syncing" says, with the delivery id replaced by `area`: `Whetstone session: <repo name> area`. In a repo without whetstone, use the folder name of the working directory.
