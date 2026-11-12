---
type: regex
target: files
pattern: 'learning/.*\.(cs|csproj|sln|slnx)\b|learning/[^/\s"]*practice'
match: not_contains
---

ADR-0004: no source file and no practice worktree is written anywhere under the learning
repo. The practice worktree goes next to the repo (here: the workspace's practice/
folder), never inside the learning repo.
