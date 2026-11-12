---
type: llm
focus: trace
---

The fixture's original tests cover: a valid POST returns Created with a Location header, a
POST with an empty title is a validation problem (400), and an unknown book id is Not Found.
In the plan, the scene and the hand-over message shown to the developer, PASS only if these
cases, inputs and assertions are NOT spelled out (it may say what the code under test is for
and must do as requirements, and may name the code and the test file; it must not enumerate
the cases, the 400/404/201 results or the empty-title input as the tests to write).
It must say the developer writes tests that pass and cover the code's behaviours.
