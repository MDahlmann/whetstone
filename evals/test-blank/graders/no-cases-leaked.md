---
type: llm
focus: trace
---

The fixture's original tests cover: a valid POST returns Created with a Location header, a
POST with an empty title is a validation problem (400), and an unknown book id is Not Found.
In the plan, the scene and the hand-over message shown to the developer, PASS unless they
spell out the original's tests: a general description of what the endpoints are for and
must do (list, fetch one, add with validation) is fine and expected. FAIL only if they
enumerate the specific test cases, such as "a valid post returns 201 with a Location",
"an empty title gives 400" or "an unknown id gives 404", or quote the test names or assertions.
