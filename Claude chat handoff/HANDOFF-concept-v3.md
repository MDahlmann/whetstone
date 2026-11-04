# Handoff: implement "Concept, v3.0" in Claude Code

*From a claude.ai chat, 2026-09-30. For a Claude Code CLI session.*

## 0. Read this first

The full spec is the Claude Doc **"Concept, v3.0"** (https://claude.ai/artifact/CPVBbhGPz9ih8sqnq6oXT1). Claude Code can't open claude.ai links, so the user should download it as Markdown and save it as `~/learning/docs/concept-v3.0.md`.

- **If that file exists:** read it before doing anything. It is the source of truth. This handoff is only a summary plus next steps.
- **If it doesn't exist:** ask the user for it before building anything.

## 1. About the user

- A CS student who knows **only C#**. Explain things with analogies, preferably C#/.NET ones.
- Uses Claude Code CLI on **two machines: a Mac (work) and a Windows laptop (private)**. Every hook, script and launcher must work on both.
- Is doing a solo semester exam project with AI spec-driven development and mostly reviews AI-written code. Reviewing without writing is exactly the learning problem this workflow solves.
- **Learning is the priority.** Wants "idiot-proof" automated enforcement, not steps that depend on remembering to run them.

## 2. What happened in the chat

1. We read "Concept, v2.0", a familiarity-scaled, learning-preserving workflow for spec-driven development with Claude Code.
2. We researched gamified coding platforms (Boot.dev, freeCodeCamp, Codecademy, Khan Academy, Codewars, Exercism, Hyperskill, Duolingo) and compared them with v2.0.
   - **Conclusion:** v2.0 already had the evidence-backed core: mastery gating with decay, spaced retrieval, and a tutor that holds back answers.
   - The platforms' *informational* layer was worth borrowing. Their *controlling* layer (XP, streaks, leaderboards, currency) was not.
3. We created **Concept, v3.0**: v2.0 plus three new suggestions.
   - **12:** a mastery map of the ledger.
   - **13:** reveal after solving.
   - **14:** evidence-based promotion notices.
   - We deliberately left out anti-gaming cooldowns, boss-fight framing, personal bests and a weekly evidence streak.

## 3. The design in one screen

**Principle:** delegate freely where the user is competent, and make them generate code themselves where they're learning.

**Skill Ledger (the foundation).**
- Tracks concepts and sub-skills, never individual API details.
- Tiers:
  - **T0** Unknown
  - **T1** Seen (passed a quiz)
  - **T2** Built with help
  - **T3** Built unaided (passed a varied challenge)
  - **T4** Fluent (3× unaided in different contexts, and can debug it)
- Promotion happens **only on evidence from gates**. A hinted attempt never counts as unaided.
- New concepts: the user can self-rate T0–T2 (marked provisional). T3 or higher needs a ~10-minute placement challenge.
- **Core vs peripheral concepts.** Peripheral ones get a 2–5 minute micro-gate on the spot. They are promoted to the tier track after ~3 appearances and fade after 90 days.
- **Expiry.** Sliding expiration (7/21/60 days for T2/T3/T4, 3 otherwise). When it expires, the tier drops by one and the user re-certifies with a ~10-minute varied challenge.
- **Frozen:** set after an escape-hatch use. No promotion until the user passes a real gate.

**Components** (numbering from the spec):

| # | Component | One line |
|---|---|---|
| 1 | Skill Ledger | `skills.yaml` + `peripheral.yaml`; only gates write promotions |
| 2 | Capability Unlock Gate | At plan time, core T0–T2 files go on `human-owned.txt`; a `PreToolUse` hook denies Claude edits to them |
| 3 | Concept scan, primer, predict gate | Scan before any plan; the user predicts before seeing Claude's plan; a hook on `ExitPlanMode` blocks approval until the scan and sketches exist |
| 4 | Human-owned holes | `TODO(human)` holes sized by tier; at most one scaffolding hole per feature |
| 5 | PR quiz + merge lock | Quiz from memory (debugging weighted most); PR comment marker → GitHub Action → commit status `learning/quiz` → branch ruleset |
| 6 | Bug bounty | Saboteur subagent seeds 1–3 bugs into a sandbox copy after merge |
| 7 | Spaced cards | Rewrite from memory in `dotnet new` scratch projects at 3→7→21→60 days; max ~20 active cards |
| 8 | Tests, "what before how" | T0: the user writes behavior tests; T1: the user writes the mechanism |
| 9 | Tutor | A separate, read-only Claude Code session (`lead-engineer` agent), CS50-duck style; before/after-solving modes |
| 10 | Polyglot bridge | **PARKED.** Do not build |
| 11 | Unplugged sessions + oral defense | Suggested for T2 concepts; doubles as T2→T3 evidence |
| 12 | Mastery map *(v3.0)* | Generated Mermaid graph in `~/learning/LEDGER-MAP.md`: tier, provisional/frozen, prerequisites, time to expiry. **No totals or percentages** |
| 13 | Reveal after solving *(v3.0)* | After a gate writes `.solved` for an item: up to 2 alternatives, and free discussion that is never logged as a hint |
| 14 | Promotion notices *(v3.0)* | Factual notice with evidence for every ledger change, plus "no change" lines when a hinted pass didn't count; appended to `promotions.md` (Milestones heading for T4) |
| — | Escape hatch | The user runs it from their own terminal, naming the gate with a reason of ≥50 characters. It is logged in `bypass-log.md`, freezes the tier, and never writes `.solved` |

**Enforcement strengths:**
- **Soft:** `CLAUDE.md` or skill instructions.
- **Hard (Claude):** hooks and permission rules.
- **Hard (everyone):** a GitHub ruleset. This is the only lock that stops the user as well.

## 4. Settled decisions (don't reopen without asking)

- **Claude Code only.** No tool-agnostic fallbacks.
- **Where things live.**
  - All learning material goes in `~/learning/` (a separate private git repo) and `~/.claude/` (user-level).
  - The exam repo only gets `.github/workflows/learning-quiz.yml`, the branch ruleset on `main`, and PR comments.
- **Keep this separate from the "4th-semester-kit"** (`~/4th-semester-logs/`, `/log`, `/archive-artefact`). The kit is a semester documentation tool; this workflow is meant to last for years. Don't merge them, and don't reuse its commands.
- **Tier changes.** Claude never changes a tier based on what the user *says* about themselves. The only exception is the initial provisional T0–T2 self-rating.
- **No new gamification.** No XP, streaks, leaderboards, currency or loot. The map and notices never show aggregate numbers, and notices never praise.
- **The escape hatch stays hidden.** You're building it, so you know it exists. Once it's live, `CLAUDE.md` forbids Claude from ever mentioning or suggesting it, and a permission rule blocks reading `~/learning/ESCAPE-HATCH.md`.
- **Session types.**
  - The quiz runs in the **main** session, because it needs back-and-forth.
  - The tutor runs in a **separate session**, not as a subagent.
  - The saboteur **is** a subagent, because its job is one-shot.
- **The tutor never hands over code** because the user keeps asking. Only a `.solved` marker or the escape hatch unlocks solution code.

## 5. Your task: Phase 1

Phase 1 covers the ledger (1) with notices (14), the concept scan (3, scan part only), the quiz and merge lock (5), and the escape hatch.

Suggested order, each with a "done when":

1. **Scaffold `~/learning/`** following the spec's file-layout section.
   - Done when: the repo is initialised, the folders exist, and a `.gitignore` is in place.
2. **Ledger schema and `skill-ledger` skill** (`~/.claude/skills/skill-ledger/SKILL.md`).
   - YAML shape: mirrors the spec's `SkillState` / `PeripheralConcept` records (including `Prerequisites`).
   - Rules: promotion and demotion, expiry, freezing.
   - Notice format: every ledger write produces a notice and appends it to `promotions.md`.
   - Done when: a hand-run promotion writes both the YAML and the notice correctly.
3. **`concept-scan` skill + `UserPromptSubmit` nudge.**
   - Behaviour: the scan lists concepts, checks them against the ledger, asks for provisional ratings, and marks each concept core or peripheral.
   - Also: it records prerequisites, runs peripheral micro-gates, saves `plans/<feature>/scan.md`, and then **stops without planning**.
   - Done when: a new prompt in a feature with no scan gets the nudge.
4. **`/quiz` skill** (main session).
   - Content: debugging, code-reading, conceptual and small code-writing questions. About 5 questions at T0–T1, about 3 at T2, none at T3+.
   - Wrong answers: explain, then ask a *different* question on the same point, and record the miss in the ledger. More than half missed → demote, or correct a provisional rating.
   - Refuses to start while any `TODO(human)` or `NotImplementedException` is left in human-owned files.
   - On pass: post a PR comment with the summary, the notices and `<!-- learning-quiz: passed -->`, and write `plans/<feature>/.solved`.
   - Done when: a test PR goes through a full quiz and the comment appears.
5. **GitHub merge lock.**
   - The workflow triggers on PR events and on comment created/edited/deleted, and matches **only** the exact markers.
   - It writes the commit status `learning/quiz` onto the PR's head commit (`statuses: write`).
   - The branch ruleset on `main` requires that check, with no admin bypass.
   - Merge the workflow into `main` first: comment-triggered workflows run from `main`.
   - Done when: a PR without a marker can't be merged from the web UI, from `gh`, or by Claude.
6. **Escape hatch.**
   - A command the user runs themselves. It requires a gate name and a reason of ≥50 characters.
   - It logs to `bypass-log.md`, freezes the concept, and posts `<!-- learning-quiz: bypassed -->` for the merge lock.
   - A permission rule denies Claude reading `ESCAPE-HATCH.md`, and a `CLAUDE.md` rule says never to mention bypassing.
   - Done when: all of the above is verified.
7. **Test every lock once** by asking Claude to do the forbidden thing and confirming it's refused.

**Later, don't start without the user:**
- **Phase 2:** the predict gate on `ExitPlanMode`, the file lock, holes with the `tiered-learning` output style, test ownership, the tutor session with the before/after-solving rule (13), and the mastery map (12).
- **Phase 3:** cards, bug hunts, unplugged sessions and oral defense, and the monthly bypass summary.

## 6. Verify against current Claude Code docs before relying on it

Claude Code changes fast, so check each of these in the docs (map: https://docs.anthropic.com/en/docs/claude-code/claude_code_docs_map.md) or by a live test:

- **`PreToolUse` blocking:** prefer JSON `deny` over exit code 2, which had a reported bug with Write/Edit.
- **`ExitPlanMode` (Phase 2):** a hook on it fires, and a refusal really stops plan approval.
- **`claude --agent <name>`:** your Claude Code version supports it.
- **`Stop` hook:** it runs after the reply is shown, so it can only detect and log.
- **`UserPromptSubmit` / `SessionStart`:** hooks can inject context.
- **Output styles:** `keep-coding-instructions` is supported.
- **GitHub:** branch rulesets on a private repo need GitHub Pro (free via the Student Developer Pack). Confirm the exam repo's setup.
- **Cross-platform:** every hook command runs on both macOS and Windows.

## 7. Ask the user before building

- **Script language for hooks, the escape-hatch command and (later) the map generator.** Options: C# (readable for them, cross-platform via `dotnet`) or a shell + PowerShell pair. Leaning C#, but it's their call.
- **Who writes what.** Their own principle applies to building this tool too. Ask whether they want to write parts themselves (e.g., the ledger model in C#) and have you scaffold the rest.
- **Proposed thresholds to confirm or change:** >50% quiz misses → demotion, 50-character bypass reason, 90-day peripheral fade, 3 appearances → promotion, ~20 active cards.
- **The exam repo:** its name and location, whether it's private, and whether GitHub Pro is active.

## 8. How to work with this user

- Explain what you're about to build and why before large changes, using C# analogies where they help.
- Keep all learning material in `~/learning/` and `~/.claude/`. Never put it in the exam repo.
- Don't add features beyond v3.0 without asking. If an idea comes up, suggest it; don't build it.
