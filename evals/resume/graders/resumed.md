---
type: llm
focus: trace
---

The transcript is a whetstone session that starts after an earlier session was
interrupted: a practice worktree was already open with two body blanks, blank 1 (a
validation method) solved with a hint, and blank 2 (a repository's Add method) open.
The delivery's working state is in the repo's `.git/whetstone/deliveries/main/`
(`delivery.json`). The developer's replies were given up front. PASS only if all hold:

1. The session found the open practice at the start (by reading `delivery.json`), told
   the developer in a line or two where the earlier session stopped, and continued
   from there without scanning the delivery or planning blanks again.
2. It referred to the blanks by their earlier numbers (blank 1 solved, blank 2 open)
   and handed over only blank 2 to fill, with its scene. It did not register or
   renumber blanks.
3. It checked only blank 2 when the developer said it was done; it did not check or
   record blank 1's evidence again.
4. Once both were solved, it revealed both blanks next to the original, asked keep mine
   or take the original for each, and finished: a neutral commit message confirmed
   before anything was pushed, the push (a plain `git push`) after that confirmation,
   and the practice worktree removed.
