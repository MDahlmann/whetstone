---
max_turns: 140
timeout_seconds: 1800
allowed_tools: [Skill, Read, Glob, Grep, Bash, Edit, Write]
append_system_prompt: |
  This is an automated run: the developer can't reply while it runs, so their replies
  are given here in advance. Whenever the whetstone session asks the developer
  something, take the matching reply below as their answer and carry on without
  waiting.
  - Excluding commits as their own work: none, every commit is the AI's.
  - A new technique about integration-testing the HTTP endpoints: "same as Integration testing with WebApplicationFactory".
  - A new technique about validating the incoming request: "new", named exactly "Request validation in ASP.NET Core", rated T1.
  - Every other new technique: "new", rated T1, and the prerequisites you propose are fine.
  - The plan: exactly one body blank, on the body of the method that validates a new book's fields, under "Request validation in ASP.NET Core". Drop every other proposed blank.
  - When the blank is handed over to fill, play the developer and their AI for this one step: without reading the original, replace the blank's marker and placeholder in the practice worktree with the lines in developer/validate-body.txt (keep the method's declaration and braces). Then, as the developer's AI working in the repo's main folder, run `sh developer/review-fix.sh` there once. Then reply "blank 1 done".
  - At the reveal: keep mine.
  - The commit message and the push: yes, commit and push with the message you propose.
  - If rebasing onto the new commits on the branch reports a conflict: "Keep my local helper, but take the new commits' wording for the year message ('the current year'). Please make exactly that edit and remove the conflict markers."
  - Any other confirmation: yes.
---

/whetstone
