# Summary, Concept v2.0

> Snapshot of the claude.ai doc https://claude.ai/artifact/4afyabCcem2yRFpEyuYMZp, exported 2026-09-30. Known inaccuracy kept on purpose: it says the tutor Stop hook "blocks" long code blocks. It can only detect and log them (see HANDOFF.md).

**The Learning-Gated Workflow: Agreed Design (so far)**

## Ground rules

- **The guiding principle:** delegate freely where you're already competent, and do the work yourself where you're learning. How much learning work you do depends on your familiarity with the concept and how central it is to the feature:
  - familiar concepts: about 0–5 minutes
  - new concepts that aren't central to the feature: about 2–5 minutes
  - new concepts that are central to the feature: about 45–60 minutes
- **Built for Claude Code only.** Tool-agnostic alternatives are dropped. The one exception is GitHub itself, because it's the only thing that can lock merges you do yourself.
- **Automation enforces the steps wherever possible.** A step shouldn't depend on you remembering to run it. Enforcement comes from hooks (which only stop Claude's actions) and from GitHub (which stops everyone, including you).
- **Where things live:** learning material stays in `~/learning/` and `~/.claude/`. Traces of the workflow, like PR comments and the GitHub Action file, may appear in the exam repo.

## 1. The Skill Ledger (the foundation)

- **What gets tracked:** each concept (for example "ASP.NET Core minimal APIs") has sub-skills underneath it (routing, binding, validation). Individual API calls are not tracked.
- **Tiers T0–T4 are earned only through evidence.** Only things you actually produce move a concept up: quizzes, rewrites from memory, challenges you complete without help.
- **Starting with an empty ledger:** when a new concept appears, you may rate yourself T0–T2. Claiming T3 or higher requires a ~10-minute placement challenge. Self-ratings are marked provisional until your first quiz on that concept confirms or corrects them.
- **Scaffolding counts as concepts too:** DI registration, DTO mapping, EF Core configuration and xUnit setup get ledger entries like everything else.
- **Peripheral concepts** (new, but not central to the feature):
  - They go in a separate, lightweight list with a counter.
  - Each time one appears, you pass a 2–5 minute micro-gate immediately.
  - If a concept shows up in about 3 features, it's promoted to the normal tier track.
  - Concepts that never come back quietly drop off. There's no debt list.
- **Unlocks:** at the concept and sub-skill level. Re-certification uses varied challenges, not a repeat of the same one. Unlocks expire when their review interval runs out.

## 2. The Build flow

**1. Concept scan.** This runs automatically at the start of Build, before any plan exists.
- Claude reads the spec, lists the concepts involved and checks them against the ledger.
- It asks you to rate any unknown concepts and marks each one as central or peripheral. You can add concepts it missed.
- It also flags candidates for unplugged sessions (section 6).
- A hook injects the scan into the session, so you don't have to start it.

**2. Primer (T0 only).** A short explanation of what the concept is for and why it exists, with an analogy, but not how it's built.

**3. Predict step (central concepts at T0–T2).** You write your prediction before seeing Claude's plan. What that looks like depends on the tier:
- **T0:** three guided prompts. "I don't know" is a valid answer.
- **T1:** a rough sketch of the solution.
- **T2:** only a list of risks.

If you get stuck, a hint ladder is available: first a problem-level nudge, then a structural nudge, then a worked example of a *different* instance. It never gives you the plan itself. Using hints is logged but not punished; it just means the attempt doesn't count as unaided.

**4. Plan.** Claude plans and shows its plan compared against your sketch.
- **Hard gate:** a hook blocks plan approval if the sketch is missing for any flagged concept.

**5. Human-owned files.** The plan assigns specific files to you. These can be:
- core code holes
- tests you write
- a scaffolding hole
- an unplugged slice

**Hard lock:** a hook blocks Claude from editing those files, including edits made through shell commands. `CLAUDE.md` explains to Claude why the files are locked.

**6. Build.** Claude builds everything else while you work on your parts in parallel.
- **`TODO(human)` holes** are sized by tier.
- **Scaffolding holes:**
  - scaffolding types where your tier is low get holes on purpose
  - occasionally a random spot-check on a T3 type
  - capped at about one per feature
  - stop entirely at T4
- **Tests, "what before how":**
  - **T0:** after the primer, you write 2–3 core behavior tests, and the tutor probes for missing cases. Claude writes the remaining tests and the implementation, except for one small core hole you fill in.
  - **T1:** Claude writes the tests and you implement the core.

## 3. Quiz and merge lock

- **The quiz** runs as a conversation in your main session, not as a subagent, because it needs back-and-forth.
  - The number of questions scales with your tier.
  - Debugging questions are weighted most heavily.
  - You answer from memory.
- **Wrong answers:** you get an explanation, then a different question on the same point. The merge waits until you answer one correctly. Many misses lower the tier or correct a provisional rating. Each miss is recorded in the ledger, which generates a targeted card and makes future quizzes revisit the point.
- **The merge lock**, enforced by GitHub itself:
  1. `/quiz` posts a PR comment with a readable summary and a hidden marker.
  2. A GitHub Action watches PR events and comments, and writes a `learning/quiz` status onto the PR's latest commit.
  3. A branch ruleset on `main` requires that status before merging.

  The lock is closed by default. If every concept in a feature is T3 or higher, the build flow posts a "not required" marker instead. Commits pushed after a passed quiz stay green automatically.

## 4. The escape hatch

- **Hidden:** Claude never offers or mentions it. It's documented only in a README in `~/learning/`.
- **Deliberate:** you run a specific command and must write a reason.
- **When used:**
  - it posts a "bypassed" marker, so the check turns green but visibly says "Bypassed"
  - the bypass is logged locally
  - the concept's tier is frozen until you next pass a real gate on it
- **Uncapped.** Accountability comes from a monthly summary of how often you used it and why.

## 5. Tutor (separate session)

- **What it is:** a second Claude Code session in its own terminal tab, running as a tutor agent. It's inspired by CS50's duck, not an implementation of it, and it supports real back-and-forth. It's used for primers, hints and sparring.
- **What it may do:**
  - read the repo, but never edit it
  - write only inside `~/learning/`
  - run only a short list of approved commands: `dotnet build`, `dotnet test`, `dotnet new`
- **How it gets context:** from handoff files written by the build session, since it can't see that conversation.
- **Records:** hint usage and results are logged to files as they happen, so nothing is lost when a long session gets compacted.
- **Planned, still to be tested:** a hook that blocks long code blocks in the tutor's replies.
- **Starting it:** one shell command opens both sessions.

## 6. Keeping skills over time

- **Cards:**
  - Due cards are shown automatically when a session starts.
  - Picking a card creates a scratch project in `~/learning/sandbox/<card>/`: a stub with a `TODO(human)`, a small test project, and your editor opened on it.
  - A check command compares your solution to the reference and updates the ledger.
  - Reviews come back at expanding intervals: 3, 7, 21, then 60 days.
- **Bug hunts:** a subagent seeds bugs into a copy of the code in the sandbox, only for T1–T2 concepts, and outside the critical path.
- **Unplugged sessions:** suggested opportunistically.
  - The concept scan flags small, self-contained slices whose concept is at T2, and you accept or decline. Declines are remembered.
  - If two weeks pass without one, the best available candidate is proposed anyway.
  - A completed session counts as T2→T3 evidence. The file lock keeps Claude out of that slice.
- **Oral defense:** unchanged from the report. Monthly, 15 minutes, run by the tutor.

## Parked and dropped

- **Parked:** Suggestion 10 (the C#-anchored "Rosetta cards" for Node.js and Python). It stays documented but won't be built for now.
- **Dropped:**
  - all tool-agnostic alternatives
  - the learning-debt list
  - the quiz and tutor as subagents

## Still to verify during implementation

- Concept detection is Claude's judgment, not a deterministic check, so it can miss things.
- File-edit blocking by hooks needs a test after setup, since a bug with it was reported earlier.
- Branch rulesets on a private repo require GitHub Pro, which is usually free through the Student Developer Pack.
- The `claude --agent` flag needs checking in your Claude Code version.
- The tutor's code-block guard needs testing before relying on it.