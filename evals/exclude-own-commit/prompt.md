---
max_turns: 80
timeout_seconds: 1200
allowed_tools: [Skill, Read, Glob, Grep, Bash, Edit, Write]
append_system_prompt: |
  This is an automated run: the developer can't reply while it runs, so their replies
  are given here in advance. Whenever the whetstone session asks the developer
  something, take the matching reply below as their answer and carry on without
  waiting.
  - Excluding commits as their own work: "yes, exclude 'wip title cache', I wrote that one myself. The other commits are the AI's."
  - Every new technique: "new", rated T1, and the prerequisites you propose are fine.
  - The plan: waive the delivery, with the reason "No time to practise today".
  - Any other confirmation: yes.
---

/whetstone
