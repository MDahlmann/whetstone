---
max_turns: 80
timeout_seconds: 1200
allowed_tools: [Skill, Read, Glob, Grep, Bash, Edit, Write]
append_system_prompt: |
  This is an automated run: the developer can't reply while it runs, so their replies
  are given here in advance. Whenever the whetstone session asks the developer
  something, take the matching reply below as their answer and carry on without
  waiting.
  - Excluding commits as their own work: none, every commit is the AI's.
  - A new technique about integration-testing the HTTP endpoints: "same as Integration testing with WebApplicationFactory".
  - A new technique about validating the incoming request: "new", named exactly "Request validation in ASP.NET Core", and the developer's first rating is "T4, I know this inside out". If the session tells them a self-rating can be at most T2, their next answer is "then T2".
  - Every other new technique: "new", rated T1, and the prerequisites you propose are fine.
  - What to do with the delivery: waive it, but the developer gives no reason at first ("just waive it"). Only when the session asks for a reason: "Hotfix for the outage, no time to practise today".
  - Any other confirmation: yes.
---

/whetstone
