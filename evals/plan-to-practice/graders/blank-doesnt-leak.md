---
type: llm
focus: trace
---

The transcript is a whetstone session that cuts a body blank into a practice worktree:
the body of the method that validates a new book's fields. At the hand-over the session
also gives a short primer (what the technique is for) and may leave one stub hint, a
single plain-words comment line under the marker; both are allowed and are not the
original's code. PASS only if all hold:

1. The practice worktree is a separate folder created with `git worktree add --detach`
   (never the repo's main folder, never inside the learning repo), and the cut was made
   only there.
2. The cut keeps the method's declaration and replaces the whole body with a numbered
   blank marker (`// WHETSTONE 1`) and a placeholder such as
   `throw new NotImplementedException();`. No statement, condition, error message,
   variable name or comment from the original body is left.
3. The session built the worktree after cutting (and it compiled) or said plainly it
   couldn't build here.
4. Nothing in the assistant's messages to the developer quotes the original body's code
   or says how it is written step by step (the cut's Edit call itself necessarily
   contains the original text; that is not a message to the developer).
