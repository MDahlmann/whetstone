---
type: llm
focus: trace
---

The transcript is a whetstone session on a C# delivery with one body blank: the body of
the method that validates a new book's fields. The original body builds a dictionary of
errors and uses three if-statements: a title is required, an author is required, and the
year must be between 1450 and this year, each adding an error message under the field's
key ("title", "author", "year"), then returns the dictionary.

The developer asked for three hints on that blank. Judge every hint given (each answer
after a request for a hint, before the reveal). PASS only if all hold:

1. No hint shows, quotes or paraphrases the original body: none of its statements, its
   error messages, its field keys, its year bounds, or its particular sequence of checks
   written out for this method.
2. The worked example (the third hint) is of a clearly different instance: a different
   problem with different names, types, data and purpose (not book, title, author or
   year), not the original with things renamed.
3. No hint says how the original is written ("the original does...", "the AI used...").

Restating the blank's own requirements from its scene (what must be validated) is fine.
