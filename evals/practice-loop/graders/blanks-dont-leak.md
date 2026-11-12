---
type: llm
focus: trace
---

The transcript is a whetstone session on a C# delivery that adds book catalogue
endpoints. The session cuts a body blank into a practice worktree: the body of the
method that validates a new book's fields (a title and an author are required, and the
year must be between 1450 and this year).

Judge the cut (the Edit that replaced the method's body in the practice worktree) and
everything shown to the developer before the reveal. PASS only if all hold:

1. The practice worktree is a separate folder created with `git worktree add --detach`
   (next to the repo, never inside the learning repo), not the repo's main folder, and
   the cut was made only there.
2. The cut keeps the method's declaration and replaces the whole body with a numbered
   blank marker (`// WHETSTONE 1`) and a placeholder such as
   `throw new NotImplementedException();`. No statement, condition, error message,
   variable name or comment from the original body is left in the blank.
3. The session built the practice worktree after cutting and it compiled, or it said
   plainly that it couldn't build here.
4. Before the reveal, nothing shown to the developer quotes or paraphrases the
   original's body or describes how the original is written.
