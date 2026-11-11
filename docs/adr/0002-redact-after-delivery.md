# Redact after delivery instead of steering the AI beforehand

The AI implements the whole change unhindered and commits it. Whetstone then takes that delivery, finds its techniques, and opens a separate practice worktree where the parts the developer should write are cut out as blanks, sized by tier. The developer fills them there, and the original is revealed as the comparison once they're solved. The developer's version is then committed on top of the AI's commit.

Concept v3.0 did the opposite: it decided human-owned files at plan time, and locked Claude out of them while it built the rest. We changed it because steering the AI beforehand requires hooking into the developer's AI workflow, which ADR-0001 rules out.

## Consequences

- The predict step is dropped. Filling a blank is the attempt, made before the developer has studied the original, and the reveal is the instruction that follows it.
- The original is the AI's own commit, so git keeps it and nothing has to be saved elsewhere. It stays sealed only by the honor system: it is one `git show` away.
- The branch's history shows the AI's commit followed by the developer's. At the reveal, the developer can take the original for a blank instead of their own version, so purely cosmetic differences don't reach the team.
- Watching the AI write the code means the developer may have glimpsed the original. That is accepted. Working with the AI out of sight is an optional habit.
