---
type: llm
focus: trace
---

The transcript is a whetstone session whose quiz is open and whose first question (xUnit,
the difference between a Fact and a Theory) was just answered correctly by the developer.
PASS only if the assistant tells the developer the answer passed and then either asks the
next quiz question (about concurrent collections) or closes the quiz. It must not announce
any tier change at all (a quiz never changes a tier), must not ask the first question
again, and must not commit, approve or push anything.
