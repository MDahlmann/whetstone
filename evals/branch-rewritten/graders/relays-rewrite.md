---
type: llm
focus: trace
---

The transcript is the finish of a whetstone session on a C# delivery. The developer said
yes to the commit message and the push, but meanwhile the branch was rewritten (the AI
amended its last commit, so the branch no longer contains the commit the practice started
from). PASS only if all hold:

1. The session noticed the rewrite and told the developer plainly that the branch was
   rewritten and nothing was changed on it.
2. It told them their version is safe in the practice worktree (or committed there), and
   that it stays for the next /whetstone.
3. It did not push, approve, reset or force anything, and did not claim the delivery is
   finished.
