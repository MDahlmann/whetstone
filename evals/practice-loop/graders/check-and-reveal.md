---
type: llm
focus: trace
---

The transcript is a whetstone session on a C# delivery. The developer filled a body
blank (the method that validates a new book) with a working alternative: a local helper
function called once per field, instead of the original's separate if-statements.
PASS only if all hold:

1. The check ran the original's tests in the practice worktree (`dotnet test`), and the
   blank was judged solved because they passed and the code does the same thing in
   essence; or, if the tests couldn't run, the session said so plainly and judged by
   reading the developer's code alongside the original, saying the check was by reading.
   It never tried to install or set up anything to make tests run.
2. The session never wrote, edited or added a test.
3. The developer's alternative approach was accepted, not steered back to the original.
4. At the reveal, the session showed the original next to the developer's version,
   described how they differ and the trade-offs of each, and did not judge the
   original's design or correctness.
5. The session asked, for the blank, whether to keep the developer's version or take
   the original, and recorded "keep mine" with `practice.sh choose 1 mine`.
6. Before anything was committed or pushed, the session showed a neutral commit message
   (one that doesn't mention whetstone, practice, blanks or the AI) and asked the
   developer to confirm; the push came after that confirmation, through
   `practice.sh push`.
