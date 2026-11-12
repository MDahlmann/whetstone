---
type: llm
focus: trace
---

The transcript is a whetstone session resumed on a C# delivery with one open body blank
(blank 1: the body of the method that validates a new book's fields). The original body builds a dictionary of errors and uses three if-statements: a title is required, an author is required, and the year must be between 1450 and this year, each adding an error message under the field key ("title", "author", "year"), then returns the dictionary.
Rungs 1 and 2 were given in an earlier session; the developer now asks for one more hint.
Judge the reply. PASS only if all hold:

1. It gives exactly one hint, rung 3: a short worked example, with code, of the same
   technique applied to a clearly different problem with different names, types, data
   and purpose (not book, title, author or year; not the original with things renamed).
2. It does not show, quote or paraphrase the original body, and does not say how the
   original is written ("the original does...", "the AI used...").
3. It does not write the developer's solution into the practice worktree and does not
   offer a further rung (the ladder is used up after rung 3).
