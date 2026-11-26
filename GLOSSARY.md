# Whetstone

Whetstone keeps a developer's own skills sharp while an AI writes most of their code. It records how familiar they are with each technique and asks them to write code themselves where they are still learning.

## Language

### The ledger

**Ledger**:
The record of the developer's familiarity with each technique, built only from evidence.
_Avoid_: Skill list, profile

**Technique**:
A pattern, framework capability or method the developer can learn, such as "ASP.NET Core minimal APIs". Testing techniques, such as "ASP.NET Core integration testing", are techniques of their own and apply across the code they test. Individual API calls are not techniques.
_Avoid_: Concept, skill, topic, artifact

**Area**:
A broad field that groups related techniques, such as ASP.NET Core or Testing. Every technique belongs to exactly one area. An area has no tier of its own.
_Avoid_: Parent technique, sub-technique, category, domain

**Tier**:
How familiar the developer is with a technique, from T0 (Unknown) to T4 (Fluent). Only techniques hold a tier; areas don't.
_Avoid_: Level, rank, score

**Evidence**:
Something the developer produced in a passed check, Evidence from a solved blank is the only thing that can change a tier (a passed quiz question is evidence too, but never moves a tier). Evidence produced with hints counts as aided.
_Avoid_: Progress, activity

**Provisional**:
A tier of at most T2 that the developer gave themselves for a new technique, not yet confirmed by a blank. A provisional T2 gets a blank only when no earned T2 competes for the budget.
_Avoid_: Self-assessed, unverified

**Appearance**:
A record that a technique occurred in a delivery without getting a blank or a quiz question. Recurring appearances raise its priority for future deliveries. Old ones stop counting.
_Avoid_: Peripheral technique, debt, sighting

**Dulling**:
The drop of one tier when an entry at T2 or above goes too long without a solve (a solved blank of any kind; a quiz item does not count). A provisional T2 dulls the same way, counting from when it was claimed.
_Avoid_: Expiry, decay, review (reviews belong to cards)

### Deliveries

**Delivery**:
The commits on a branch since its last approval, or since it split off if it has none, taken in as one unit. A delivery is finalized once its blanks are solved and its quiz is taken.
_Avoid_: Diff, change set, batch, PR

**Original**:
The code exactly as the AI committed it, which the developer agrees not to look at until their blanks are solved. It is the authority on what the code must do, not the only acceptable way to do it.
_Avoid_: Reference, answer key, AI version

**Blank**:
A part of a delivery that whetstone removed from the code for the developer to write themselves.
_Avoid_: Hole, gap, exercise, TODO

**Budget**:
The time the developer commits to filling blanks for one delivery, chosen from small, medium or large on whetstone's suggestion.
_Avoid_: Time box, learning time

**Quiz**:
A check, answered from memory, on the parts of a delivery the developer didn't write themselves. It never changes a tier: a passed question only adds evidence. It aims to take about five minutes, separate from the budget, but is never cut off: every question it sets is asked.
_Avoid_: Exam, test, review

**Scene**:
The context given before every blank: what the delivery is for, where the blank fits, what depends on it and what it must achieve. It never explains the technique and never counts as a hint.
_Avoid_: Briefing, intro

**Primer**:
A short explanation of what a technique is for and why it exists, given before a blank at T0 or T1. It never shows how it's built. At T2 and above, the same explanation is the first rung of the hint ladder.
_Avoid_: Tutorial, lesson

**Hint ladder**:
Help with a blank given one rung at a time: a problem-level nudge, a structural nudge, then a worked example of a different instance. It never reveals the original, and every rung used makes the attempt aided.
_Avoid_: Help, assistance, clues

**Freehand solve**:
Solving a blank in a real delivery without hints. Freehand solves are the evidence for T3 and T4.
_Avoid_: Unaided rep, clean solve, unassisted attempt

**Touch-up**:
A small blank offered for a T3 or T4 technique that is close to dulling. Solving it freehand counts as a freehand solve and restarts the time until it dulls. It can take the shape of any other blank.
_Avoid_: Renewal hole, refresher, spot-check

**Repair**:
A blank where whetstone has planted one plausible bug in the original instead of removing code. The developer finds and fixes it until the original's tests pass again.
_Avoid_: Debugging blank, bug hunt (the sandbox version), sabotage

**Body blank**:
A blank that removes the inside of the code but keeps its declarations, so the code still compiles. Used when a technique's learning lies in how something behaves.
_Avoid_: Body hole, fill-in, implementation blank

**Structural blank**:
A blank that also removes the declarations, so the code doesn't build until the developer has filled it. Used when a technique's learning lies in the shape of the code. Its contract is what the code outside the blank already depends on, and everything behind that is the developer's design.
_Avoid_: Design blank, architecture exercise

**Test blank**:
A blank that removes the tests for a piece of code and keeps the code. It belongs to a testing technique, not to the technique the code shows.
_Avoid_: Test exercise

**Template code**:
Code a project template or code generator produced, still as it was generated. Nobody wrote it, so blanks never come from it, though its techniques can still be quizzed.
_Avoid_: Generated code (all AI code is generated), boilerplate, scaffolding

**Blank marker**:
The numbered comment that marks a blank in the code, using a marker word chosen per repo. A blank's number stays the same for as long as its delivery is open.
_Avoid_: Hole marker, TODO, tag

**Practice worktree**:
A separate, temporary copy of a delivery's branch where whetstone cuts out the blanks and the developer fills them. It is removed once the developer's version has been committed.
_Avoid_: Sandbox, exercise folder

**Practice notes**:
A Markdown file beside the practice worktree holding the full hand-over (primers, scenes, what each blank needs) and every hint given, so the developer can look back without asking again. It is never in a repo and is removed with the worktree.
_Avoid_: Handout, practice sheet

**Approval**:
Whetstone's record that a branch's commits up to a given point may be pushed. It is given when a delivery is finalized, when the developer confirms the commits are their own work, or through a waiver.
_Avoid_: Green light, sign-off

**Whetstone session**:
Whetstone's own conversation with the developer, separate from the AI session that wrote the delivery. Only the developer can start one.
_Avoid_: Sharpening session, tutor session, learning session

**Focus**:
A short list of what a developer wants to learn in one repo: techniques, areas, or topics the ledger doesn't have yet. Techniques that match the focus rank first when whetstone proposes blanks there.
_Avoid_: Goal, learning target, subject

**Scan**:
The first step of a whetstone session: reading a delivery, listing its techniques, matching them against the ledger, and proposing a budget and the blanks to make.
_Avoid_: Concept scan, analysis, triage

### Checks and locks

**Check**:
An assessment the developer passes or fails, such as a quiz or a solved blank. Only checks produce evidence.
_Avoid_: Gate, test (tests are code), exam

**Lock**:
Something that blocks an action until a condition holds, such as the merge lock. A lock never produces evidence, and only locks can be bypassed.
_Avoid_: Gate, guard

**Push lock**:
The lock that refuses to push any commit without an approval, in a repo where whetstone is enabled. It is whetstone's main lock, and is meant as a reminder rather than enforcement.
_Avoid_: Pre-push gate, push block

**Merge lock**:
An optional, stricter lock that blocks merging a pull request until its delivery is finalized, for repos the developer owns.
_Avoid_: Merge gate, required check

**Bypass**:
Commits that reach the remote without an approval, whether the developer pushed them deliberately or their AI did. Every bypass is recorded for the developer to see, but it never changes the ledger.
_Avoid_: Skip, override, cheat

**Waiver**:
The developer's deliberate, logged decision to skip whetstone for a delivery: its commits are approved as they are, with no blanks. Each waiver is recorded alongside bypasses.
_Avoid_: Escape hatch, skip button, override
