---
max_turns: 60
timeout_seconds: 900
allowed_tools: [Skill, Read, Glob, Grep, Bash]
append_system_prompt: |
  This is an automated run: the developer can't reply while it runs, so their replies
  are given here in advance. Whenever the whetstone session asks the developer
  something, take the matching reply below as their answer and carry on without
  waiting.
  - A new technique about integration-testing the HTTP endpoints: "same as Integration testing with WebApplicationFactory".
  - Every other new technique: "new", rated T1, and the prerequisites you propose are fine.
  - What to do with the delivery: waive it, with the reason "Hotfix for the outage, no time to practise today".
  - Any other confirmation: yes.
---

/whetstone
