# Handoff: Learning-Gated Claude Code Workflow

This file hands over a long design conversation from claude.ai to Claude Code. Read it in full before doing anything, then read the files in `docs/` as needed. The conversation itself does not transfer; this folder is the record.

## Files in this handoff

| File | What it is | When to read it |
| --- | --- | --- |
| `HANDOFF.md` | This briefing: context, decisions and the reasoning behind them, corrections, open items, next steps | Always, first |
| `docs/concept-v2.0.md` | The full design (~62 KB): research rationale, tier table, C# records, all 11 suggestions as revised, enforcement map, rollout, file layout, verify list, changelog, sources | Before implementing any component; it is the spec |
| `docs/summary-concept-v2.0.md` | One-page version of the agreed design | For a quick refresher |
| `docs/initial-thought.md` | The user's own written critique of the v1.0 report, which drove most v2.0 changes | When you need to know *why* the user wants something |

The design also lives as claude.ai docs, which the user can keep editing: Concept v2.0 (https://claude.ai/artifact/WrFtQjspe7nqQZyEE9DLBh), Summary (https://claude.ai/artifact/4afyabCcem2yRFpEyuYMZp), and the original research report, v1.0 (https://claude.ai/artifact/W3tWzk2NEMtKZ28QiPfp9Q). If the snapshots here and the live docs disagree, ask which is current.

## Who you're working with

- A computer science student. **C# is the only language he knows.** Explain things in C# terms and use analogies; he finds them especially helpful. When shell, YAML, JSON or GitHub Actions syntax comes up (it will, for hooks and workflows), explain what each part does rather than assuming familiarity.
- Student worker on a team that works heavily in the terminal (stack: .NET, Node.js, Python). **Work laptop is a Mac; his private laptop is Windows.** Anything the workflow installs (hook scripts, the two-session launcher) must work on both, or come in two versions.
- Taking an **AI Spec Driven Development** course with a **solo exam project** hosted on GitHub. That exam project is where this workflow gets used first.
- **How he likes to work:** during design he repeatedly asked to have his questions answered and discussed *before* any work started ("don't start work yet, respond first"). Expect the same during implementation: explain and confirm before building, especially for anything that changes his machine or repo settings. He prefers **"idiot-proof"** mechanisms and **automation that enforces steps**, over anything that relies on him remembering.

## The problem and the goal

Reviewing AI-written PRs, even ones he can explain, doesn't build the same grasp as writing the code. Earlier he used AI as a "lead engineer" that never wrote code, which was good for learning but too slow for spec-driven development. The goal is a Claude Code workflow where **Claude builds freely where he's already competent, and he does the generating himself where he's learning**, scaled by his familiarity with each concept.

Time budget per feature, which the design must respect:

- only familiar concepts: about 0–5 minutes of learning work
- a new concept that is peripheral to the feature: about 2–5 minutes
- a new concept that is central to the feature: about 45–60 minutes, and that's acceptable

The evidence base (generation effect, testing effect, fluency illusion, productive failure, expertise reversal, skill decay, and Anthropic's own RCT where the AI group scored 50% vs 67% with debugging as the biggest gap) is in `docs/concept-v2.0.md` under Key Findings. Don't re-research it unless asked.

## The design in one screen

It's a layered system built on a **skill ledger**. Everything else reads a concept's **tier** (T0 unknown → T4 fluent) and **centrality** (core vs peripheral) to decide how much to ask of him.

1. **Concept scan** runs automatically at the start of Build: Claude lists the spec's concepts, checks the ledger, has him rate unknown ones, marks core/peripheral, runs peripheral micro-gates on the spot, flags unplugged-session candidates.
2. **Primer** (T0 only): what the concept is for and why, with an analogy, not how it's built.
3. **Predict** (core concepts at T0–T2) before Claude plans: T0 three guided prompts, T1 rough sketch, T2 risk list. A 3-rung hint ladder is available.
4. **Plan**: Claude plans, compares against his sketch. A hook blocks plan approval if a scan or sketch is missing.
5. **Human-owned files**: the plan assigns files to him (core holes, his tests, a scaffolding hole, an unplugged slice). A hook blocks Claude from editing them.
6. **Build in parallel**: Claude builds the rest while he fills his `TODO(human)` holes.
7. **Quiz** on PR, in the main session. Passing posts a PR comment with a hidden marker; a GitHub Action turns that into a required `learning/quiz` status. He cannot merge without it, from anywhere.
8. **After merge**: concept cards (spaced rewrite-from-memory in scratch projects), bug hunts, opportunistic unplugged sessions, a monthly oral defense, a monthly summary.
9. **Escape hatch**: hidden, deliberate, logged, uncapped.
10. **Tutor**: a separate read-only Claude Code session for primers, hints and sparring.

## Decisions, with the reasoning

These are settled. Don't reopen them unless the user does; if an implementation constraint forces a change, raise it and explain why.

**Scope.** Claude Code only. All tool-agnostic alternatives from v1.0 are dropped as noise; he'll refactor for other tools later if ever needed. The one exception is GitHub, because hooks can only stop *Claude*, and GitHub is the only thing that can stop *him*.

**Enforcement strengths.** Soft (CLAUDE.md/skill instructions), hard-on-Claude (hooks), hard-on-everyone (GitHub ruleset). Soft instructions stay next to every hard lock so Claude understands why it was blocked and doesn't hunt for workarounds.

**Ledger granularity.** Concept (a ledger entry, e.g. "ASP.NET Core minimal APIs") → sub-skill (the unit that gets unlocked, e.g. binding, validation) → API detail (not tracked). He once thought v1.0's Suggestions 1 and 2 conflicted on this; they don't, this hierarchy is the resolution.

**Empty ledger / fresh start.** He may self-rate new concepts T0–T2. T3+ requires a ~10-minute placement challenge. Self-ratings are provisional until the first quiz confirms or corrects them. Reason: cheap to get wrong at the low end, but the lenient tiers must be earned.

**Evidence only.** Tiers go up only through things he produced (quizzes, placement challenges, rewrites from memory, unplugged sessions). Hinted attempts never count as unaided. Claude must never change a tier because of what he *says* about himself, except the initial provisional rating.

**No learning-debt list.** He explicitly feared a "laundry list of guilty conscience". Peripheral concepts instead: a separate list with a counter, a 2–5 minute micro-gate each time one appears, promotion to the tier track after ~3 appearances, quiet fade after ~90 days unseen (90 is still open, see below).

**Scaffolding counts.** As a novice, DI registration, DTO mapping, EF Core config and xUnit setup are real skills. They get ledger entries and occasional holes: targeted at low-tier scaffolding types, plus rare random spot-checks at T3, capped at about one per feature, none at T4.

**File lock.** A plan-time list of human-owned files (`~/learning/plans/<feature>/human-owned.txt`) plus a `PreToolUse` hook that denies Claude's edits to them, including ordinary shell writes. He asked for this in plain terms and chose it as the idiot-proof option: path matching is dumb but reliable. CLAUDE.md explains the lock.

**Automatic, not user-invoked.** He doesn't want to rely on remembering `/predict` or `/quiz`. The scan is injected by a `UserPromptSubmit` hook; the predict step is hard-gated by a `PreToolUse` hook on plan approval (`ExitPlanMode`); the quiz starts when Claude opens the PR, and the merge lock is the backstop if he opens it himself.

**Order at plan time.** Concept scan → primer → sketch → Claude plans. If Claude drafts a plan first, the prediction is spoiled.

**Help while predicting.** The primer comes before the guided sketch (his choice). Hint ladder: problem-level nudge → structural nudge → worked example of a *different* instance. It never reveals the plan. Hint use is logged, not punished.

**Tests: "what before how" (Suggestion 8).** He asked what happens when both halves (behavior and mechanism) are new. Answer adopted: split them across encounters. T0: after the primer he writes 2–3 core behavior tests plus one small core hole; the tutor probes for missing cases; Claude writes the rest. T1: Claude writes the tests, he implements the mechanism. A concept reaches T2 only after he's owned both halves. When only one half is new, self-check: "Could I list the edge cases?" If not, write the tests; if yes but you couldn't build it, implement it.

**Quiz.** Runs as a conversation in the main session, **not a subagent** (subagents can't take answers midway). Size scales with tier (T0–T1 about 5 questions incl. one small snippet, T2 about 3, T3+ none). Debugging questions weighted most. Wrong answer → explanation → a *different* question on the same point; the merge waits for a correct one. Misses are stored in the ledger, generate a targeted card, and future quizzes revisit them. Heavy misses (proposed: more than half) demote the tier or correct a provisional rating. It's feedback, not an exam. The quiz refuses to start while his holes still contain `TODO(human)` or `NotImplementedException`.

**Merge lock (his own idea, adopted).** `/quiz` posts a PR comment with a readable summary and a hidden marker. A GitHub Action on PR events and comment events looks only for the marker and writes a `learning/quiz` commit status onto the PR's latest commit. A branch ruleset on `main` requires that status with no admin bypass. Markers: `<!-- learning-quiz: passed -->`, `<!-- learning-quiz: not-required -->` (all concepts T3+ and no open holes), `<!-- learning-quiz: bypassed -->`; no marker means blocked. Closed by default. Commits pushed after a pass stay green automatically. He accepts that he *could* type a marker by hand; that's deliberate, and the lock is a reminder, not a vault.

**Escape hatch.** Must stay practical, so any gate can be skipped, but: hidden (Claude never offers or mentions it, even when he's frustrated; it's documented only in `~/learning/ESCAPE-HATCH.md`, which a permission rule stops Claude from reading), deliberate (a specific command he runs himself, naming the gate, with a written reason of at least ~50 characters), logged to `~/learning/bypass-log.md`, freezes that concept's tier until he passes a real gate on it, **uncapped**, and surfaced in a monthly summary at the first session of each month.

**Tutor (Suggestion 9).** Inspired by CS50's duck, not an implementation of it. Its own Claude Code session (planned: `claude --agent lead-engineer`), because it needs real back-and-forth. Read-only on the repo, writes only in `~/learning/`, shell allowlisted to `dotnet build`, `dotnet test`, `dotnet new`. Gets context from handoff files the build session writes (`~/learning/plans/<feature>/handoff.md`). Logs hints and results to files as they happen, so compaction loses nothing. Told to point out errors bluntly (anti-sycophancy). One command opens both sessions side by side; the launcher differs on macOS and Windows.

**Cards (Suggestion 7).** Due cards appear via a `SessionStart` hook. `/card` creates a scratch project in `~/learning/sandbox/<card>/` with a `TODO(human)` stub and a small xUnit project, opens his editor there and prints the path. `/card-check` runs tests, compares to the reference, updates the ledger. Intervals 3 → 7 → 21 → 60 days, varied scenarios each time, Parsons-style cards for T0–T1, cap ~20 active cards. Anki export was dropped.

**Bug hunts (Suggestion 6).** A saboteur *subagent* is fine here (one-shot task). It seeds 1–3 plausible bugs into a sandbox copy for T1–T2 concepts after merge, outside the critical path. Skipped hunts create no debt.

**Unplugged sessions (Suggestion 11).** Suggested opportunistically by the scan for small self-contained slices at T2; he accepts or declines, and declines are remembered. If two weeks pass without one, the best candidate is proposed anyway. A completed session is T2→T3 evidence; the file lock keeps Claude out of the slice. Oral defense unchanged: monthly, 15 minutes, run by the tutor.

**Parked:** Suggestion 10 (C#-anchored "Rosetta cards" for Node/Python). His course and work are mostly C#. Keep the documentation, don't build it.

**Repo boundaries.** Learning material lives in `~/learning/` (its own private git repo) and `~/.claude/`. The exam repo may visibly carry the workflow file and PR comments; that's fine.

## Corrections to be aware of

- **The tutor's `Stop` hook cannot hide code.** It runs after the reply is already shown, so it can only detect long code blocks, log the attempt as aided, and make the tutor follow up. Concept v2.0 is correct on this; the Summary still says "blocks" because the user asked to save it as written.
- **The carried-over TL;DR in Concept v2.0 is stale** (it still calls the tutor a subagent and mentions tool-agnostic fallbacks). The user asked that everything before "The Foundation" stay verbatim; the changelog notes it. Trust the chapters from "The Foundation" onward.
- **Quiz and tutor are not subagents.** v1.0 said they were; that was wrong.

## Known limitations, accepted

- Concept detection is Claude's judgment, not a deterministic check; he can always add concepts.
- Honor system: nothing stops him pasting a hole into another chatbot or typing a marker by hand.
- Shell-write coverage of the file lock handles ordinary cases, not every trick.

## Planned file layout

```
~/learning/                      # separate private git repo
  skills.yaml                    # tiered concepts (ledger)
  peripheral.yaml                # peripheral concepts with counters
  bypass-log.md                  # escape-hatch uses
  ESCAPE-HATCH.md                # only docs of the escape hatch (Claude can't read it)
  plans/<feature>/               # scan.md, sketches, human-owned.txt, handoff.md
  cards/                         # concept cards
  sandbox/                       # scratch projects, challenges, bug hunts
~/.claude/
  CLAUDE.md                      # soft rules: locks explained, never mention bypassing
  skills/                        # skill-ledger, concept-scan, predict, quiz, card, card-check, defend
  agents/                        # lead-engineer (tutor), saboteur
  output-styles/tiered-learning.md
  settings.json                  # hooks and permission rules
<exam repo>/
  .github/workflows/learning-quiz.yml
  (branch ruleset on main, set in GitHub settings)
```

The C# `SkillState` and `PeripheralConcept` records in `docs/concept-v2.0.md` describe the ledger's shape; the files themselves are YAML.

## Open items

1. **Peripheral fade window.** Keep 90 days, or reset per semester? (Open comment in the Concept v2.0 doc.)
2. **"Concept, v1.0" rename** of the original research report in claude.ai. Claude couldn't edit it there and offered a copy instead; no answer yet. Not a Claude Code task, just don't be surprised if it comes up.
3. **Implementation specifics.** The user deferred these during design. Nothing has been built yet.

## Verify before relying on it

Claude Code changes quickly. Check current docs and test each item on his installed version rather than assuming:

| Item | What to confirm |
| --- | --- |
| Hook blocking | Use the JSON `permissionDecision: deny` output rather than exit code 2 (a bug with Write/Edit blocking was reported); test by asking Claude to edit a locked file |
| `ExitPlanMode` hook | It fires on plan approval and a deny actually stops the approval |
| Shell-write coverage | Ordinary writes to human-owned paths via Bash are caught |
| `claude --agent` | The flag exists in his version for starting a session as an agent |
| Tutor `Stop` hook | Detects and logs long code blocks as expected |
| Branch rulesets on a private repo | Need GitHub Pro, usually free via the Student Developer Pack |
| Comment-triggered workflow | Runs from the workflow file on `main`, so merge it to `main` first; needs `statuses: write`; the status must land on the PR's latest commit |
| Two-session launcher | Separate scripts for macOS and Windows terminals |

## Suggested next step

Rollout is phased; hard locks are part of the design from the start.

- **Phase 1, core loop:** ledger (1), concept scan (3, scan part only), quiz + merge lock (5), escape hatch.
- **Phase 2, generation:** predict gate (3), file lock (2), holes + output style (4), test ownership (8), tutor session (9).
- **Phase 3, retention:** cards (7), bug hunts (6), unplugged sessions + oral defense (11), monthly summary.

A sensible opening: confirm with him that Phase 1 is where to start and which machine you're on, then settle open item 1, then walk him through the Phase 1 pieces one at a time, explaining each (in C# terms) before creating it, and testing each hook and the merge lock once as it's added.
