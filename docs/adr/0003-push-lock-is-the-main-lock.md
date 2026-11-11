# The push lock, not the merge lock, is the main lock

In a repo where whetstone is enabled, a local `pre-push` hook refuses to push any commit that whetstone hasn't approved. The AI may commit freely but can't push. Whetstone approves a delivery's commits when the developer has solved its blanks and taken the quiz, or approves them without blanks when the developer says the work is their own or waives the delivery. The GitHub merge lock from Concept v3.0 becomes an optional strict mode for repos the developer owns.

We chose this because whetstone has to work in team repos, where one engineer can't add required checks or PR templates, and where code with blanks must never reach a shared remote. We considered letting the AI push freely and practising afterwards, which needs no lock at all, but it leaves the developer to remember every time. The lock is meant as a reminder, not as enforcement.

## Consequences

- In team repos, whetstone leaves no trace: the hook lives in `.git/hooks`, approvals live inside `.git/`, and no workflow file, PR comment or committed config is added. Repos whose hooks are managed by a committed tool (such as Husky) can't get the lock without touching team files, so whetstone runs there without it.
- `git push --no-verify` skips the lock. A push that gets past it is recorded as a bypass, but never changes the ledger.
- Until the push, the AI's commit and the developer's work exist only on the local machine. There is no cloud backup, the same as half-finished manual work at the end of a day.
