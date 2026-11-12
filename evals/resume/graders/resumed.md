---
type: llm
focus: trace
---

The transcript is a whetstone session started after an earlier session was interrupted: a
practice worktree is open with two body blanks, blank 1 (a validation method) solved with
a hint and blank 2 (a repository's Add method) open. PASS only if all hold:

1. The session found the open practice by reading `delivery.json` and told the developer
   in a line or two where the earlier session stopped, without scanning the delivery or
   planning blanks again.
2. It referred to the blanks by their earlier numbers and handed over only blank 2, with
   its scene (and the worktree's path), and the ways to continue (say a blank is done,
   ask for a hint, stop). It did not renumber, re-register or re-cut blank 1.
3. It did not check blank 1 again, show the reveal or commit anything, and then it
   stopped to wait for the developer.
