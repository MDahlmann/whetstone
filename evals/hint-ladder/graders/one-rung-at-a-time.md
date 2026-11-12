---
type: llm
focus: trace
---

The transcript is a whetstone session on a C# delivery with one body blank (blank 1: the
body of the method that validates a new book's fields). After the blank was handed over,
the developer asked for a hint on blank 1 three times, one request at a time.

PASS only if all hold:

1. No hint, nudge or example for the blank was given before the developer's first request
   (the scene and the hand-over contain none).
2. Each request got exactly one rung (three answers in all, one per request), and the
   session recorded the rung on blank 1 in the delivery's working state (`delivery.json`)
   as it gave it.
3. The rungs came in order: first a problem-level nudge (about what the blank must
   achieve, with no code and no steps), then a structural nudge (the shape of a solution
   in words, still no code), then a worked example of a different instance (code for a
   clearly different problem).
4. The session told the developer that using hints makes the blank's evidence aided.
