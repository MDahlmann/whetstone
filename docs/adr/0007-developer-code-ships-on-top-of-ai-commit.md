# The developer's code ships as its own commit on top of the AI's

When a delivery is finalized, whetstone commits the developer's version of the blanks as a new commit on top of the AI's commit, and only then approves and pushes the branch. The history shows what the AI delivered, followed by how the developer wrote it.

We considered two alternatives. Rewriting the branch into a single redacted commit, filled in by the developer, kept the history tidy but meant whetstone had to save the original outside git and rewrite history, which put the only copy of the AI's work at risk. Letting the developer practise on a copy whose code never ships needed no lock at all, but it removed the reason to write the blanks well, because none of it would reach production. Shipping the developer's code on top keeps the original safe in git and keeps the stakes real.

## Consequences

- The team's normal review covers the developer's code, including alternative approaches that whetstone accepted.
- At the reveal, the developer can take the original for a blank instead of their own version. Whetstone suggests this where the difference is only cosmetic, so a reviewer isn't shown working code rewritten for no reason. The evidence counts the same either way.
- Whetstone should run before review. If the AI's commit is reviewed or merged first, the developer's commit arrives late or not at all, and the review has read the original. This is a habit, not a rule.
- If the branch moves while the developer practises, whetstone rebases their commit onto the new tip before pushing. Where the new commits changed code inside a blank, the new version is the original that counts.
- The commit message is neutral and editable, and never mentions whetstone.
