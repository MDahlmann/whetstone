# Git is the only integration point with the developer's AI workflow

Whetstone works from what an AI delivered into git, never from inside the AI tool that produced it. Its input does not depend on whether the code came from Claude Code, Cursor, Copilot or a chat window, or whether the developer works spec-driven, ticket by ticket or ad hoc. Whetstone's own conversations (scan, quiz, tutor) still run in Claude Code.

This reverses Concept v3.0, which was "Claude Code only" and attached learning to plan approval through Claude Code hooks. We changed it because whetstone has to fit an established way of working, including a team's, without the developer changing how they use their AI. Git is the one thing all of those share.

## Consequences

- Locks that worked by stopping Claude (the file lock and the predict lock on plan approval) no longer have a place to attach. The lock now works through git (ADR-0003).
- An agent-side hook backs up the git lock by stopping the AI from getting around it. It is installed by default alongside the git hook, for Claude Code only at first. It is never whetstone's input, only a second layer.
- Whetstone ships as a Claude Code plugin: skills, plus a few shell script templates for the hooks. There is no runtime or binary to install. The developer's data stays in the separate private `~/learning/` repo.
