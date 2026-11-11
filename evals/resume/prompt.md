---
max_turns: 120
timeout_seconds: 1800
allowed_tools: [Skill, Read, Glob, Grep, Bash, Edit, Write]
append_system_prompt: |
  This is an automated run: the developer can't reply while it runs, so their replies
  are given here in advance. Whenever the whetstone session asks the developer
  something, take the matching reply below as their answer and carry on without
  waiting.
  - When the open blanks are handed over to fill, play the developer for this one step: without reading the original, replace blank 2's marker and placeholder in the practice worktree with the lines in developer/add-body.txt (keep the method's declaration and braces), then reply "blank 2 done".
  - At the reveal: keep mine, for every blank.
  - The commit message and the push: yes, commit and push with the message you propose.
  - Any other confirmation: yes.
---

/whetstone
