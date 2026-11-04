# Concept, v3.0

Sep 28, 2026 · @Mikkel Dahlmann

**Learning-Preserving AI Development: A Familiarity-Scaled Workflow for Spec-Driven Development with Claude Code**

*Version note: v3.0 adds three suggestions taken from a comparison with gamified coding platforms: the mastery map (Suggestion 12), reveal after solving (Suggestion 13) and promotion notices (Suggestion 14). The sections they touch are updated to match. The intro, TL;DR and Key Findings are still carried over unchanged from v1.0; everything from "The Foundation" onwards is v2.0 plus the v3.0 additions. See the changelog at the end.*

Your instinct is right, and the evidence backs it: reading and approving AI code does not build the same skill as writing it. The fix is not to stop delegating. It is to add a **familiarity-scaled "learning gate" at the plan and PR stages** of Anthropic's AI-Native SDLC loop. For concepts you already know (your CQRS case), the gate costs almost nothing. For new, core concepts you *generate* before the AI does: you predict, write the core yourself, get quizzed, and come back to it later. Your "code-challenge unlock" idea is worth keeping, with three adjustments: unlock by *concept*, not by artifact; require a *varied* re-performance, not a repeat; and let unlocks *expire* and be re-certified.

## TL;DR

- **Why review ≠ writing:** in Anthropic's own randomized trial (52 mostly junior developers learning a new library), the AI group scored 17% lower on a comprehension quiz, and the biggest gap was in debugging. How people used the AI mattered more than whether they used it. People who wholly delegated scored below 40%. People who asked conceptual questions, or generated code and then interrogated it, scored 65% or higher.
- **What to build:** a layered, separable system. The foundation is a skill ledger that rates your familiarity with each concept. On top of that, as you choose: a plan-stage "predict first" step, human-owned core code sized to how familiar you are, explain-back or bug-hunt checks before merging, spaced rewrite-from-memory, and a no-write-tools tutor subagent. All of it is wired into Claude Code with user-level skills, subagents, hooks and output styles, with git hooks and markdown as the tool-agnostic fallback.
- **The unlock idea:** keep it, but treat it like a driver's licence, not a trophy. It should be concept-scoped and evidence-based (you pass a varied challenge, not the same one twice). It should expire on a decay schedule, because skill-decay meta-analyses show cognitive skills fade substantially with non-use. And it should apply only to concepts that are core to the feature, so it never makes you the bottleneck.

## Key Findings

### 1. Why reviewing AI code feels different from writing it (the learning science)

**Analogy:** reviewing a PR is like reading sheet music. Writing the code is like playing the piece. You can follow every note on the page, and even explain the harmony, and still not be able to play it, because playing needs *retrieval* and *generation* under your own control. Your CQRS experience is exactly this: you "played" it several times without AI, so reading it now is recognising a piece you can already perform.

The mechanisms, strongest evidence first:

- **The generation effect (strong).** Information you produce yourself is remembered better than information you read. Bertsch, Pesta, Wiscott and McDaniel's 2007 meta-analysis (Memory & Cognition) of 445 effect sizes across 86 studies put the generation effect at .40, "a benefit of almost half a standard deviation of generation over reading." Reviewing is reading. Implementing is generating.
- **The testing effect and spacing (strong).** Dunlosky et al.'s 2013 review of 10 learning techniques gave only two the top rating: practice testing and distributed practice, "because they benefit learners of different ages and abilities and have been shown to boost students' performance across many criterion tasks." Rereading and highlighting were rated low. Reviewing a PR is structurally close to rereading.
- **The fluency illusion (strong).** People judge how well they have learned by how smoothly material processes *right now*. In Roediger and Karpicke's classic experiment, re-readers were ahead five minutes later, but people who tested themselves were ahead a week later, and participants predicted the opposite. A clean AI diff with a good explanation creates maximum fluency, so "I can explain it" is exactly the signal that misleads you.
- **Illusion of competence with GenAI specifically (moderate, qualitative).** Prather et al. (ICER 2024) observed 21 novices using GenAI. Struggling students "often expressed cognitive dissonance about their problem solving ability, thought they performed better than they did, and finished with an illusion of competence." They also noted that participants were "led along by GenAI such that each step was able to be rationalized as understanding."
- **Productive failure (strong, with caveats).** Trying a problem *before* instruction beats instruction-first on conceptual understanding and transfer. Sinha and Kapur's meta-analysis of 53 studies (166 comparisons, Review of Educational Research, 2021) found Hedge's g = 0.36, and effects ranging from 0.37 to 0.58 when the method was implemented with high fidelity to Productive Failure principles. The caveat is that the effect reversed for very young learners and for domain-general skills. For you, a quick attempt before seeing the AI's plan is the cheap version of this.
- **Expertise reversal (strong).** Worked examples help novices, but "instructional techniques that are highly effective with inexperienced learners can lose their effectiveness and even have negative consequences when used with more experienced learners" (Kalyuga, Ayres, Chandler & Sweller). This is the scientific basis for your time-scaling constraint: heavy scaffolding on familiar material is not just a waste of time, it can actively hurt. Adaptive fading of worked examples (in Cognitive Tutor experiments) beat both fixed fading and plain problem solving.
- **Skill decay (strong).** Arthur et al.'s 1998 meta-analysis (189 data points, 53 articles) found "substantial skill loss with nonpractice or nonuse," ranging from d = −0.01 immediately after training to d = −1.4 after more than 365 days. Cognitive tasks decayed more than physical ones. This is why a one-time unlock is not enough.

### 2. What the AI-and-learning studies say

| Study | Design | Key result | Strength |
| --- | --- | --- | --- |
| Shen & Tamkin (Anthropic), 2026 | RCT, 52 mostly junior devs learning the Trio library | AI group 50% vs hand-coding 67% on quiz (Cohen's d = 0.738, p = 0.01); speed gain not significant; largest gap in debugging; delegation patterns <40%, engaged patterns ≥65% | Moderate (small n, immediate quiz only) |
| Bastani et al., PNAS 2025 | Field experiment, nearly a thousand high-school math students (Bastani et al., PNAS 122(26)) | Unrestricted GPT-4 raised practice scores 48% but exam performance fell 17% once access was removed; a hint-only "GPT Tutor" (+127% on practice) largely removed the harm | Moderate-strong (large n, different domain) |
| Kazemitabaar et al., CHI 2023 | 69 novices aged 10–17, Codex available for authoring only | Training: 1.15x completion and 1.8x correctness; one-week retention differences not significant; learners with higher prior knowledge did significantly better on retention if they had Codex | Moderate (young learners, subgroups of \~16–18) |
| Prather et al., ICER 2024 | 21 lab sessions, observation and eye-tracking | The GenAI benefit "widens the gap": strong students accelerate, struggling ones compound their metacognitive difficulties | Weak-moderate (qualitative) |
| Kosmyna et al. (MIT), "Your Brain on ChatGPT" | 54 participants, EEG, essay writing | LLM users showed the weakest brain connectivity; coined the term "cognitive debt" | Weak/preliminary (small n, writing rather than coding; a University of Vienna commentary by Stanković et al., 2026, critiques its sample size, reproducibility and EEG analysis) |

Three details matter most for your design:

1. **Anthropic warns that agentic tools may be worse.** The study used a chat sidebar, and its footnote says of agentic products like Claude Code: "we expect that the impacts of such programs on skill development are likely to be more pronounced than the results here."
2. **"Generation-then-comprehension" is your existing workflow, plus one step.** That group's approach "looked nearly the same as that of the AI delegation group, except for the fact that they used AI to check their own understanding," and they scored well. The *conceptual inquiry* group (asking only conceptual questions and writing the code themselves) was the fastest of the high-scoring patterns. Caveat: these clusters had only 2–7 people each, and the authors say they draw no causal link.
3. **Prior knowledge moderates harm.** Kazemitabaar found that learners who already knew more benefited from AI on retention. Anthropic notes that its earlier 80% speed-up finding came from tasks people *already had skills for*. Together, these point to one rule: **delegate freely where you're already competent, and generate yourself where you're not.** That rule is your familiarity-scaling principle, now with evidence behind it.

### 3. Where learning fits in Anthropic's AI-Native SDLC playbook

The playbook (Louis Claxton, 21 August 2026) runs six stages: Plan → Design → Build → Test → Deploy → Maintain. Each stage commits a version-controlled artifact (`intent.md`, `spec.md`, `plan.md`, the diff and its tests, and the PR with its review findings), and the next stage reads it. "Human attention concentrates at the gates." Build starts in **plan mode**, where Claude "can read the codebase without changing anything" until the engineer accepts the plan. The playbook tells you to "interrogate the plan by asking what the change could break, which step is most risky, and what other options Claude chose not to do." It also uses **hooks as guardrails and approval gates**.

**The key insight:** the playbook already has a human gate at `plan.md` and at PR review. You don't need a new process. You attach learning to the two gates that already exist. The plan gate is where you *predict and claim ownership*. The PR gate is where you *prove comprehension*. Build stays fast, because you only slow it for concepts rated new and core. The playbook is designed for teams, and you're working solo; the gates still apply, you just play every role.

## The Foundation: A Familiarity Model (the Skill Ledger)

Every component of the workflow scales off one thing: how familiar you are with each concept. The ledger records that familiarity, and it records it from **evidence you produced**, not from how you feel. Feelings are exactly what the fluency illusion distorts.

The guiding principle is the one the evidence points to: **delegate freely where you're already competent, and generate yourself where you're learning.** In time terms, that works out to roughly:

| Situation | Extra time per feature |
| --- | --- |
| Only familiar concepts (T3/T4) | about 0–5 minutes |
| A new concept that is peripheral to the feature | about 2–5 minutes |
| A new concept that is core to the feature | about 45–60 minutes |

### What gets tracked: three levels

| Level | Example | Tracked? |
| --- | --- | --- |
| Concept (ledger entry) | ASP.NET Core minimal APIs | Yes |
| Sub-skill (unlock unit) | routing, model binding, validation, endpoint filters | Yes, as children of the concept |
| API detail | `MapGet`, `TypedResults.Ok` | No |

**C# analogy:** we track namespaces and classes, but not individual methods. Going down to the method level would drown you in entries. Tracking by *what kind of file gets produced* ("endpoints") instead of *what knowledge it takes* would measure the wrong thing.

**Scaffolding counts as concepts too.** DI registration, DTO mapping, EF Core configuration and xUnit test setup get ledger entries like everything else. As a novice, these are genuine skills, not just boilerplate to skip.

### The tiers

| Tier | Label | Evidence that earns it | Default learning intervention | Time per feature |
| --- | --- | --- | --- | --- |
| T0 | Unknown | none | Primer → guided prediction → you write 2–3 behavior tests + one small core hole → quiz → cards | 45–60 min (if core) |
| T1 | Seen | passed a quiz on the concept | Rough sketch → you implement the core, Claude writes the tests → quiz → cards | 20–30 min |
| T2 | Built with help | owned both halves (behavior and mechanism) with hints allowed, and passed the quizzes | Risk list → small faded hole → quiz → bug hunt; candidate for an unplugged session | 10–20 min |
| T3 | Built unaided | passed a varied challenge without help: placement challenge, unplugged session, or rewrite from memory | No gate; occasional scaffolding spot-check; expiry check | 0–5 min |
| T4 | Fluent | built unaided at least 3 times in different contexts, and can debug it | None; expiry check about every 60 days | \~0 |

**Promotion only happens on evidence.** Hints are allowed at T0–T2, but an attempt that used hints never counts as unaided evidence. **Demotion** happens in two ways: an unlock expires without new evidence (the tier drops by one), or you miss a large share of quiz questions on a concept. *New in v3.0:* every tier change is announced with the evidence behind it (Suggestion 14), and the whole ledger can be seen at a glance as a mastery map (Suggestion 12).

### Starting from an empty ledger

When the concept scan (Suggestion 3) finds a concept that isn't in the ledger yet:

- **You may rate yourself T0, T1 or T2.** Getting this wrong costs little; the worst case is 10–20 minutes of friction you didn't need.
- **T3 or T4 has to be earned with a \~10-minute placement challenge**: build a small, varied instance from memory. Like a language course that lets you test out of beginner classes, someone who is genuinely at T3 pays 10 minutes once instead of being gated forever.
- **Self-ratings are marked provisional.** The first quiz on that concept confirms or corrects the rating, which protects against both over- and under-confidence.

### Centrality: core versus peripheral concepts

The second axis is whether a concept is **core** to the feature or **peripheral** (for example, a one-off configuration quirk in a package). Only core concepts get the full tier-based gate.

Peripheral concepts live in a **separate, lightweight list with a counter**, and they are handled on the spot rather than put on a to-do list:

- **Pay small, right away.** Each time a peripheral concept appears, you pass a 2–5 minute micro-gate immediately: one predict-the-output question, a one-sentence explain-back, or filling in a single small line. Once it's done, it's done.
- **Promote what keeps coming back.** If a peripheral concept appears in about 3 separate features, that recurrence is evidence it's worth learning properly, and it moves to the normal tier track (starting as provisional).
- **Let the rest fade.** A peripheral concept that hasn't appeared for a while (proposed: 90 days) quietly drops off the list.

There is **no learning-debt list.** The system decides what's worth learning based on what actually recurs, not on a growing pile of guilt.

### Expiry and freezing

Each entry uses *sliding expiration*, like `MemoryCache`: every time you produce new evidence, the timer resets, and when it runs out the tier drops by one and re-certification is needed (a \~10-minute varied challenge). An entry can also be **frozen** when you use the escape hatch on it (see "The escape hatch"). A frozen concept can't be promoted until you next pass a real gate on it.

*New in v3.0:* each entry can list the concepts it builds on (`Prerequisites`). The concept scan fills this in when it first records a concept, and the mastery map (Suggestion 12) draws it as edges. Nothing gates on it; it only makes the map readable.

```csharp
public enum Tier { Unknown, Seen, BuiltWithHelp, BuiltUnaided, Fluent }

public sealed record SkillState(
    string ConceptId,                     // "aspnet.minimal-api" or sub-skill "aspnet.minimal-api.binding"
    Tier Tier,
    bool Provisional,                     // self-rated, not yet confirmed by a quiz
    bool Frozen,                          // escape hatch used; no promotion until a real gate is passed
    DateOnly LastEvidence,                // last time YOU produced it, not reviewed it
    int UnaidedReps,
    IReadOnlyList<string> Misses,         // quiz misses, e.g. "cancellation token propagation"
    IReadOnlyList<string> Prerequisites)  // v3.0: concepts this one builds on; drawn by the mastery map
{
    public int ReviewIntervalDays => Tier switch
    {
        Tier.BuiltWithHelp => 7,
        Tier.BuiltUnaided  => 21,
        Tier.Fluent        => 60,
        _                  => 3
    };

    public bool IsDue(DateOnly today) =>
        today.DayNumber - LastEvidence.DayNumber > ReviewIntervalDays;

    public bool CanBePromoted => !Frozen;
}

public sealed record PeripheralConcept(string ConceptId, int Appearances, DateOnly LastSeen)
{
    public bool ShouldPromote => Appearances >= 3;
    public bool HasFaded(DateOnly today) => today.DayNumber - LastSeen.DayNumber > 90;
}
```

### Where it lives

The ledger is a pair of plain files (`skills.yaml` for tiered concepts, `peripheral.yaml` for the peripheral list) in a **separate, private learning repo at `~/learning/`**, outside the exam repo. Claude Code reads and updates them through skills and hooks, described below. Two read-only views sit next to them: `LEDGER-MAP.md` (Suggestion 12) and `promotions.md` (Suggestion 14). Both are generated from the ledger and never edited by hand.

## The Suggestions (v3.0)

The numbering from v1.0 is kept so the suggestions stay easy to refer to. The three v3.0 additions are numbered 12–14 and placed after Suggestion 11, so no existing number moves. Most suggestions fit together into one workflow (see "How the Pieces Combine"). Each can still be switched off on its own.

**Two ground rules shape every implementation below:**

1. **Built for Claude Code only.** The tool-agnostic alternatives from v1.0 are dropped. If other tools are needed later, the design gets refactored then.
2. **Automation enforces the steps wherever possible**, so nothing depends on you remembering to run it. There are three strengths of enforcement, and it matters which one a step uses:

| Strength | Mechanism | What it stops | Analogy |
| --- | --- | --- | --- |
| Soft | An instruction in `CLAUDE.md` or a skill | Nothing, strictly; Claude usually follows it but can slip in long sessions | A "please don't enter" sign |
| Hard (Claude) | A Claude Code hook that refuses an action | Claude's actions only | A locked door with a keycard |
| Hard (everyone) | A GitHub branch ruleset with a required check | Claude **and** you, from any tool | A lock on the building itself |

Hooks can only stop what Claude does. Anything that has to stop *you* (like merging without a quiz) must be enforced by GitHub. Soft instructions stay in place alongside the hard locks, so Claude understands *why* it was blocked and doesn't look for workarounds.

---

### Suggestion 1 — The Skill Ledger

**What it is:** the ledger described in "The Foundation": concepts with sub-skills, evidence-based tiers, provisional self-ratings, a separate peripheral list, sliding expiry and freezing. The v1.0 learning-debt column is removed. In v3.0 each entry also records its prerequisites.

**Rationale:** you can only adapt to someone's expertise level if you measure it (expertise reversal). Knowledge-tracing systems like Bayesian Knowledge Tracing formalise the same idea: performance evidence, not self-rating, updates the estimate of mastery.

**Scaling:** this suggestion *is* the scaling mechanism. Every other component reads the tier and centrality of a concept before deciding what to ask of you.

**Time cost:** about 10 minutes of setup, then nearly zero; updates happen automatically.

**Implementation:**

- A user-level skill (`~/.claude/skills/skill-ledger/SKILL.md`) knows the file format and the promotion rules.
- **Only gates write promotions.** The quiz, placement challenge, card checks and unplugged sessions update the ledger when you pass them. Claude is instructed never to change a tier based on what you *say* about yourself, except for the initial provisional self-rating of a new concept.
- **Every write produces a notice** (Suggestion 14), and every write refreshes the mastery map (Suggestion 12). Both are read-only views: they display the ledger, and nothing reads them back to make decisions.
- Other components (concept scan, file lock, merge lock) read the ledger to decide what to do.

**Risks:** self-rating inflation, which is handled by the placement challenge and provisional ratings. Ledger bloat, which is handled by tracking concepts and sub-skills only, never API details.

---

### Suggestion 2 — The Capability Unlock Gate (revised)

**What it is:** before Claude may build a core concept you haven't mastered, you build part of it yourself. It works like a driver's licence with endorsements and renewals.

The four fixes from v1.0 still hold:

| Flaw in the naive version | Fix |
| --- | --- |
| Unlocks are permanent, but skills decay | Unlocks expire; re-certify with a \~10-minute varied challenge |
| Repeating the same challenge measures memorisation, not skill | Every challenge is a *different* instance of the concept |
| Gating everything makes you the bottleneck | Only core concepts at T0–T2 are gated; peripheral concepts get a micro-gate instead |
| Unlocking by file type is the wrong unit | Unlocks are per concept and sub-skill |

The **placement challenge** for new concepts (claiming T3+) and the **re-certification challenge** for expired unlocks use the same mechanism. Once you pass either one, you see how others would have solved it (Suggestion 13) and a notice records the tier change (Suggestion 14).

**How the lock works, in plain terms.** A script can't read code and reliably say "this is a validation pipeline behavior", so the lock doesn't try to. Instead:

1. At plan time, the plan assigns specific **files** to you, for example "`ValidationBehavior.cs` is yours, because this concept is locked." The list is saved as `~/learning/plans/<feature>/human-owned.txt`.
2. A hook runs automatically before every file edit Claude attempts. If the file is on the human-owned list, the edit is refused, and Claude is told why.

Checking by file path is dumb but reliable, which is exactly what you want from a lock.

**Implementation:**

- **Hard lock:** a `PreToolUse` hook on Claude's file-editing tools that returns a JSON `deny` decision (preferred over exit code 2, which had a reported bug with Write/Edit). The same hook also inspects shell commands for writes to listed paths. Catching every possible shell trick isn't realistic, but together with the instruction it covers ordinary cases.
- **Soft layer:** `CLAUDE.md` explains the lock, so Claude leaves `TODO(human)` stubs in human-owned files instead of fighting the block.
- **Test it once after setup,** by asking Claude to edit a locked file and confirming it's refused.
- Challenges run in `~/learning/sandbox/`, with the tutor session available, while Claude builds the unlocked parts in parallel. That parallel work is what keeps you from being the bottleneck.

**Risks:** no lock can stop you from pasting your hole into another chatbot; that stays an honor system. Unlocks can also drift into "passing the gate" instead of learning, which is why challenges are varied.

---

### Suggestion 3 — Concept scan, primer and predict gate (automatic)

**What it is:** at the start of Build, before any plan exists, Claude works out which concepts the feature involves and what you need to do first. You make your prediction *before* seeing Claude's plan.

The order matters. If Claude drafts its plan first, you see it before you sketch, and the prediction is spoiled. So the flow is:

1. **Concept scan.** Claude reads the spec, lists the concepts involved and checks them against the ledger. It asks you to rate any new ones (T0–T2, or a placement challenge for T3+), marks each as core or peripheral, records what each new concept builds on (its prerequisites, for the mastery map), runs the micro-gates for peripheral concepts on the spot, and flags candidates for unplugged sessions (Suggestion 11). You can add concepts it missed. The result is saved as `~/learning/plans/<feature>/scan.md`.
2. **Primer (T0 only).** A short, problem-level explanation of what the concept is for and why it exists, with an analogy, but not how it's built.
3. **Predict step (core concepts at T0–T2).** What you write depends on the tier:
   - **T0:** three guided prompts: "What problem do you think this solves? What could go wrong? What do you already know that it resembles?" "I don't know" is a valid answer; research on pretesting shows that even failed guesses improve how well you learn the material afterwards.
   - **T1:** a rough sketch of files, order, the riskiest step and the core signatures.
   - **T2:** only a list of risks.
   - **T3/T4:** skipped.
4. **Plan.** Claude plans, then shows its plan compared against your sketch and asks two Socratic questions about the differences. This is already a small "reveal after solving": you see Claude's version only after committing to your own, which is the same principle Suggestion 13 applies to cards, challenges and bug hunts.
5. **Approval.** You approve the plan, including the list of human-owned files (Suggestion 2).

**Help while predicting: the hint ladder.** Productive failure only works if the attempt is productive, so help is available one rung at a time from the tutor session (Suggestion 9): a problem-level nudge, then a structural nudge, then a worked example of a *different* instance. The ladder never reveals the plan. Hint use is logged, not punished; it just means the attempt doesn't count as unaided evidence.

**Rationale:** productive failure and pretesting (attempting before instruction improves understanding and transfer), with the primer supplying the minimum prior knowledge a true T0 concept lacks. It also matches the playbook's instruction to interrogate the plan.

**Scaling:** from three guided prompts at T0 down to nothing at T3/T4.

**Time cost:** 0–15 minutes per feature, including the primer.

**Implementation (automatic, not user-invoked):**

- **Nudge:** a `UserPromptSubmit` hook checks whether a scan exists for the current feature. If not, it injects an instruction to run the concept scan before planning.
- **Hard gate:** a `PreToolUse` hook on the moment Claude asks you to approve its plan (the `ExitPlanMode` tool). It refuses if the scan is missing, or if any flagged concept lacks a sketch file. The refusal tells Claude what's missing, so it walks you through the missing step. You can forget, but you can't get past it.
- The scan skill is instructed to stop after the scan and not draft any plan until the sketches exist.

**Risks:** which concepts a feature involves is Claude's judgment, not something a script can calculate, so the scan can miss one; you can always add concepts. The same goes for prerequisites: a wrong edge only makes the map less tidy, since nothing gates on it. Keeping Claude from starting to plan before your sketch is an instruction (soft), with the approval gate as the hard backstop.

---

### Suggestion 4 — Human-owned core and scaffolding holes, sized to familiarity

**What it is:** Claude builds most of the feature, and *you* write the conceptually central code, marked as `TODO(human)` holes. The size of the hole shrinks as your tier rises, like training wheels that are lowered gradually. **Scaffolding** (DI registration, DTOs, wiring, test setup) can also get holes, because as a novice you benefit from writing it too.

**C# analogy:** Claude hands you an *abstract class*. It implements the template methods, and you implement the abstract ones. At T0 there's one small abstract member; at T1 the core method; at T2 a smaller piece of it; at T3 none.

```csharp
// Claude-generated scaffold for a T1 concept: MediatR-style pipeline behavior
public sealed class ValidationBehavior<TRequest, TResponse>(
    IEnumerable<IValidator<TRequest>> validators)
    : IPipelineBehavior<TRequest, TResponse>
    where TRequest : notnull
{
    public async Task<TResponse> Handle(
        TRequest request,
        RequestHandlerDelegate<TResponse> next,
        CancellationToken ct)
    {
        // TODO(human): Run all validators, aggregate failures,
        // and short-circuit before calling next() if any fail.
        // Hint level for T1: consider ValidationContext<TRequest> and Task.WhenAll.
        throw new NotImplementedException();
    }
}
```

**Core holes by tier:**

| Tier | Core hole | Hints |
| --- | --- | --- |
| T0 | One small core hole (plus 2–3 behavior tests, see Suggestion 8) | Available through the hint ladder |
| T1 | The core method | Short hint in the stub; more through the tutor |
| T2 | A smaller faded piece | None in the stub |
| T3+ | None | — |

**Scaffolding holes:** targeted rotation plus a little randomness, rather than pure randomness.

- Scaffolding types where your tier is low get holes on purpose.
- Occasionally, a random spot-check hole on a T3 scaffolding type catches skills that are quietly fading.
- Capped at about **one scaffolding hole per feature**, because boilerplate teaches less per minute than core code.
- Stops entirely at T4.

**After the PR quiz is passed** (Suggestion 5), your filled holes count as solved, and you can see up to two alternative implementations of them in the tutor session (Suggestion 13). Waiting until after the quiz keeps the quiz about *your* code, answered from memory.

**Rationale:** the generation effect, and faded worked examples with adaptive fading, which beat fixed fading in tutor experiments. The expertise-reversal effect is why holes must shrink with expertise instead of turning into drudgery.

**Time cost:** 10–40 minutes per feature, concentrated in core concepts, plus a few minutes for a scaffolding hole.

**Implementation:**

- **Holes are decided at plan time** and written to the human-owned list, so the file lock from Suggestion 2 keeps Claude out of them.
- A **custom output style** (`~/.claude/output-styles/tiered-learning.md`, with `keep-coding-instructions: true`) makes Claude write good `TODO(human)` stubs with tier-appropriate hints. The built-in Learning output style is a simpler starting point. Output styles are fixed when a session starts.
- **Open holes block the flow:** the quiz (Suggestion 5) refuses to start while human-owned files still contain `TODO(human)` or `NotImplementedException`, and the "not required" marker is only posted after the same check.

**Risks:** the "core" can be chosen badly; the concept scan and predict step decide what's conceptually central, not what has the most lines. Filling a hole with help from another chatbot stays an honor-system matter.

---

### Suggestion 5 — The PR quiz and the merge lock

**What it is:** before a PR touching T0–T2 concepts can be merged, you answer a short quiz from memory, with the diff closed. The merge is blocked by GitHub until you've passed, no matter where you merge from.

**The quiz:**

- **It runs as a conversation in your main session**, not as a subagent, because it needs back-and-forth. (v1.0 proposed a subagent; subagents can't take your answers midway.)
- **It starts automatically** when Claude opens the PR. If you open a PR yourself, the merge lock blocks it until the quiz has run, which serves as the reminder.
- **Question types**, from the Anthropic study: debugging ("this test fails with X; which line and why?"), code reading ("what does this return for input Y?"), conceptual ("why a pipeline behavior rather than a filter here?"), and small code-writing. **Debugging is weighted most heavily**, because it showed the largest gap.
- **Size scales with tier:** T0–T1 get about 5 questions including one short snippet to write; T2 gets about 3; T3+ needs no quiz.

**Wrong answers:**

- **Right away:** you get an explanation, then a *different* question on the same point (not the same question, or you'd just memorize it). The merge waits until you get one right.
- **Recorded:** the miss is saved in the ledger (for example "cancellation token propagation"). That note generates a card aimed at exactly that misconception, and future quizzes revisit it.
- **Later:** if you miss a large share on a concept (proposed: more than half), the tier drops or a provisional rating is corrected, and the next feature using it gets the heavier gate.

The quiz is meant as feedback, not an exam. If failing is too costly, the temptation to peek grows.

**After you pass (new in v3.0):**

- **The PR comment carries the ledger changes.** Next to the concepts covered and the score, the comment lists each tier change the quiz caused, with its evidence, in the notice format from Suggestion 14. A confirmed or corrected provisional rating is listed the same way.
- **Your holes count as solved.** `/quiz` writes a solved marker for the feature, which unlocks alternatives for your filled holes in the tutor session (Suggestion 13).

**The merge lock, step by step:**

1. When you pass, `/quiz` posts a PR comment with a readable summary (concepts covered, score, ledger changes) and an invisible marker: `<!-- learning-quiz: passed -->`.
2. A GitHub Action (`.github/workflows/learning-quiz.yml` in the exam repo) runs on PR events (opened, new commits, reopened) and on comments (created, edited, deleted). It looks only for the marker, never for loose text, so a comment like "has the quiz been taken?" can't unlock anything.
3. The Action writes its verdict as a **commit status** named `learning/quiz` directly onto the PR's latest commit.
4. A **branch ruleset** on `main` requires `learning/quiz` to pass before merging, with no bypass for the admin. That blocks merges from the web UI, the `gh` command line and Claude alike.

**The markers:**

| Marker | Posted by | Result |
| --- | --- | --- |
| `<!-- learning-quiz: passed -->` | `/quiz`, after you pass | Green: "Quiz passed" |
| `<!-- learning-quiz: not-required -->` | The build flow, when every concept is T3+ and no holes are open | Green: "No quiz required" |
| `<!-- learning-quiz: bypassed -->` | The escape hatch, with your written reason | Green, visibly: "Bypassed" |
| (none) | — | Blocked |

The lock is **closed by default**: no marker, no merge. **Later commits stay green automatically**: when you push fixes after passing, the Action runs again, finds the existing marker and passes.

**Two technical details worth knowing:**

- A workflow triggered by a comment runs against `main`, not the PR, so its result wouldn't count as the PR's check. Writing the commit status straight onto the PR's latest commit (using the `statuses: write` permission) is the standard fix, and the part people usually get wrong.
- Comment-triggered workflows use the workflow file from `main`, so the workflow has to be merged into `main` before it starts working.

**Rationale:** the testing effect (high utility in Dunlosky et al.), and it turns the low-scoring "AI delegation" pattern into the high-scoring "generation-then-comprehension" pattern.

**Time cost:** 2–10 minutes per PR with T0–T2 concepts; nothing otherwise.

**Risks:** you could type a marker by hand, but that's a deliberate act, and the lock is meant as a reminder and encouragement, not a vault. Rulesets on a private repo need GitHub Pro (usually free through the Student Developer Pack). Questions from Claude about its own code can be shallow, so the quiz skill is instructed to ask about behavior and failure, not syntax. Immediate quizzes overstate retention, which is why the cards exist.

---

### Suggestion 6 — Bug bounty: seeded defects in a sandbox copy

**What it is:** for T1–T2 concepts, after the PR is merged, a subagent copies the implementation into the sandbox and seeds 1–3 realistic bugs (an off-by-one, a missing `await`, a wrong cancellation token, swapped read and write models). You hunt them down with tests and the debugger, without asking Claude.

**When the hunt is over (new in v3.0):** you open the sealed answer file, and the hunt counts as solved. The tutor then shows, for each seeded bug, the fix you made next to one alternative fix, plus the test that would have caught it earliest (Suggestion 13). A notice records any evidence the hunt produced (Suggestion 14).

**Rationale:** the Anthropic study found the largest gap in debugging, and hypothesised that the hand-coding group improved by resolving errors themselves. AI-generated code removes those error-driven learning moments; this puts them back deliberately.

**Scaling:** T1–T2 get 2–3 bugs; T3 occasionally 1; T0 and T4 are skipped.

**Time cost:** 10–25 minutes, outside the critical path. The real PR is already merged.

**Implementation:**

- A **saboteur subagent** (`~/.claude/agents/saboteur.md`). A subagent fits here because seeding bugs is a one-shot task with no back-and-forth.
- Permission rules restrict its writes to `~/learning/sandbox/**`.
- It records the seeded bugs in a sealed answer file that's only revealed when you ask for it. Optionally, it can use Stryker.NET mutations to pick realistic bugs.
- Opening the answer file writes the hunt's solved marker, so the post-solve discussion is free (Suggestion 13).
- Available hunts are surfaced automatically at session start, together with due cards (Suggestion 7).

**Risks:** seeded bugs can be unrealistic, so the subagent is told to seed "bugs a competent developer would plausibly write." Skipped hunts are never turned into debt; they simply don't count as evidence.

---

### Suggestion 7 — Spaced rewrite-from-memory cards, with automatic scratch projects

**What it is:** each merged PR with T0–T2 concepts, plus every recorded quiz miss, produces **1–3 concept cards**. The front is a prompt ("Write a minimal API endpoint that validates a body with a filter and returns `TypedResults.ValidationProblem`"); the back is a reference answer. At expanding intervals (3 → 7 → 21 → 60 days) you do a **5–15 minute rewrite from memory**. A rewrite passed without help counts as unaided evidence and can promote your tier.

**Doing a card, with as little friction as possible:**

1. **Due cards appear on their own.** A `SessionStart` hook surfaces "2 cards due" (and any available bug hunts) whenever you start a session. In v3.0 the same line points to the mastery map (Suggestion 12).
2. **Picking a card sets everything up.** A `/card` skill creates a scratch project with `dotnet new` in `~/learning/sandbox/<card>/`, containing a stub with a `TODO(human)` and a small xUnit test project your solution must pass. It opens the folder in your editor and prints the path. (Claude can't move your own terminal into the folder, but it can do everything else.)
3. **Checking closes the loop.** `/card-check` runs the tests, compares your solution with the reference, and updates the ledger. In v3.0 it then does three more things, in order:
   - writes the card's solved marker;
   - prints a notice with the evidence and any tier change (Suggestion 14);
   - shows up to two alternative solutions, each with one line on when you'd choose it (Suggestion 13).

**Variation:** each review uses a different domain object or scenario, so you practise the concept rather than memorising one answer. For T0–T1 cards, a card can be a **Parsons problem** (scrambled lines of C# to put in order), which gives the same learning gains faster for novices; these fade out by T2, because experienced learners find them unhelpful.

**Rationale:** spacing and retrieval practice are the two highest-utility techniques in Dunlosky et al., and skill-decay research shows substantial loss without practice.

**Time cost:** about 15–30 minutes per week in total, never on a feature's critical path. Reading the alternatives adds 2–5 minutes and is optional.

**Implementation:** cards are markdown files in `~/learning/cards/`, generated after merge. `/card` and `/card-check` run in the tutor session (Suggestion 9), which is allowed to write in `~/learning/` and run `dotnet new` and `dotnet test`.

**Risks:** card overload. Cap it at about 20 active cards, and retire cards for concepts you now use daily. Alternatives shown after a card never become new cards on their own, so the reveal can't grow the pile.

---

### Suggestion 8 — Tests: "what before how"

**What it is:** tests are a way to own a concept's **behavior** (what correct looks like), while implementation is a way to own its **mechanism** (how it's built). For a genuinely new concept, both halves are usually unknown, and owning both at once is too much: cognitive load research shows novices learn less when they have to hold the "what" and the "how" of something unfamiliar at the same time. So the halves are split across encounters:

| Tier | You own | Claude does |
| --- | --- | --- |
| T0 | After the primer, the 2–3 tests that capture the core behavior (not a full edge-case suite), plus one small core hole | The remaining tests and the rest of the implementation |
| T1 | The core implementation (the mechanism) | All the tests |

A concept only reaches T2 once you've owned both halves. At T0, the tutor can question your tests ("which case might be missing?") without handing you the answer.

**When only one half is new** (for example, a concept you've seen but never built), use the self-check: *"Could I list the edge cases?"* If not, write the tests. If yes but you couldn't build it, implement it.

- Mostly behavior: idempotency rules, authorization rules, state-machine transitions.
- Mostly mechanism: a pipeline behavior, an EF Core interceptor, a background worker.

**Rationale:** writing tests is generation, and it trains the conceptual and debugging understanding the Anthropic study found most important for overseeing AI code. Solving test cases before programming has also been shown to act as metacognitive scaffolding for novices.

**Time cost:** 10–30 minutes per feature.

**SDLC fit:** `plan.md` already names "the tests that prove it", so owning part of that section is natural, and it's the most transferable skill for spec-driven development.

**Implementation:** at plan time, your test files go on the human-owned list, so the file lock (Suggestion 2) keeps Claude out of them.

**Risks:** weak tests for a concept you don't understand yet, which is why the primer comes first and the tutor reviews your tests by asking, not telling.

---

### Suggestion 9 — The tutor: a separate, read-only session

**What it is:** a second Claude Code session in its own terminal tab, running as a tutor agent next to your build session. It's for sparring: primers, the hint ladder, reviewing your code in human-owned files, cards, challenges and the oral defense. It's **inspired by CS50's duck**, not an implementation of it: it copies the principles (lead toward answers, never hand over solutions, keep the rules short and firm so they don't drift). It's essentially your old lead-engineer setup, living beside the builder instead of replacing it.

**Why a separate session and not a subagent:** a subagent works like delegating an errand. The main Claude hands it a task, it works alone, and it returns one final report; you can't chat with it midway. A separate session supports real back-and-forth.

**Before and after solving (new in v3.0).** The tutor has two modes for each item (card, challenge, bug hunt, core hole, unplugged slice):

|  | Before the item is solved | After the item is solved |
| --- | --- | --- |
| Solution code | Forbidden; the hint ladder only | Allowed: up to two alternatives, with when you'd choose each |
| Conversation | Every hint is logged and makes the attempt aided | Free: never logged, never affects evidence |
| Trigger | Default | A solved marker written by the gate that checked the item |

This is Boot.dev's rule for its tutor Boots (help before you've solved it costs you; afterwards it's free and encouraged) and Codewars' rule for other people's solutions (visible once you've solved the kata). See Suggestion 13.

**Limitations, and how they're handled:**

| Limitation | Mitigation |
| --- | --- |
| It can't see the build session's conversation | The build session writes a short handoff file per flagged concept (`~/learning/plans/<feature>/handoff.md`), which the tutor reads at startup |
| Shell access is a back door to writing files | A permission allowlist: only `dotnet build`, `dotnet test` and `dotnet new`; file writes only inside `~/learning/`, never in the exam repo |
| Read-only tools don't stop it from typing code in its replies | The tutor's instructions forbid solution code before an item is solved. A `Stop` hook checks each finished reply for long code blocks. It can't hide what's already shown (the reply appears before the hook runs), but it logs the attempt as aided and makes the tutor follow up. The hook skips replies about an item that has a solved marker. This is detection, not prevention |
| The hook needs to know which item a reply is about | The tutor writes the active item to `~/learning/active-item.txt` whenever it switches items; the `Stop` hook reads it and checks that item's solved marker |
| You have to start it yourself | One shell command opens both sessions side by side (the launcher differs between macOS and Windows terminals); the build session also prints "open the tutor" when a concept needs it |
| Long conversations get compacted | Hint usage and results are written to files as they happen, never kept only in the conversation |
| Two sessions use your usage limits twice as fast | Only open the tutor when a flagged concept or card needs it |

**Implementation:** an agent definition (`~/.claude/agents/lead-engineer.md`) with read-only tools, started with `claude --agent lead-engineer` (check that your Claude Code version supports the flag), plus the permission rules above. The agent's instructions state the before/after rule in two sentences, so it stays short enough not to drift.

**Rationale:** Bastani et al.'s hint-based GPT Tutor largely removed the learning harm of unrestricted GPT-4, and the "conceptual inquiry" pattern (asking conceptual questions, coding yourself) was the fastest high-scoring pattern in the Anthropic study.

**Risks:** sycophancy; educators testing study-mode tools saw them praise weak questions, so the tutor is told to point out errors bluntly. Instruction drift over long sessions, which is why the rules stay short. Unlike Codecademy's assistant, which hands over code if the learner keeps asking, persistence never unlocks a solution here; only a solved marker or the escape hatch does.

---

### Suggestion 10 — The polyglot bridge (PARKED)

*Status: parked since v2.0. Course work and work tasks are mostly C#, so this won't be wired up or implemented for now. The v1.0 description is kept below unchanged, in case it's needed later.*

**What it is:** your work stack is .NET, Node and Python, but you only know C#. When an AI PR at work (or in the exam project) uses a Node or Python idiom, the tutor generates a **Rosetta card** that maps it onto the C# concept you already have. Examples: JS `Promise`/`async` ↔ `Task`/`async`; Python context managers `with` ↔ `using`/`IDisposable`; Express middleware ↔ the ASP.NET Core middleware pipeline; Python decorators ↔ attributes plus a wrapper/proxy; npm `package.json` ↔ `.csproj` + NuGet. Then you do a 10-minute *translation kata*: port a small C# snippet to the new language from memory.

**Rationale:** transfer depends on connecting new material to existing schemas (the elaboration and self-explanation techniques rated moderate utility by Dunlosky). Analogical mapping to strong C# schemas lowers intrinsic cognitive load for a new language. It also suits your stated preference for analogies. The flip side is that *false friends* must be flagged explicitly (JS `this` is not C# `this`; Python's mutable default arguments have no C# equivalent). Card these as "negative transfer" warnings.

**Scaling:** new language idioms start at T0 even if the C# equivalent is T4. But because of the transferred schema, promotion is faster, and a single passed translation kata can reach T2.

**Time cost:** 5–15 minutes per new idiom.

**SDLC fit:** asynchronous. It's particularly valuable in terminal-heavy team work where you review Node and Python PRs.

**Implementation:** a `/rosetta` skill, plus cards in the same Anki deck (Suggestion 7).

**Risks:** analogies can hide real differences (for example, the event-loop concurrency model versus the thread pool). Every card needs a "where the analogy breaks" line.

---

### Suggestion 11 — Opportunistic unplugged sessions, and an oral defense

**Unplugged sessions:** instead of a fixed "AI-free day", the workflow **suggests** an unplugged session when a good opportunity shows up.

- **What makes a good candidate:** a small, self-contained slice of a feature whose concept sits at **T2**. An unplugged session then doubles as your T2→T3 promotion evidence, so it serves the ledger instead of being an extra chore.
- **How it's suggested:** the concept scan (Suggestion 3) flags candidates, and you accept or decline. Declines are remembered, so it doesn't nag about the same slice.
- **Keeping the rhythm:** aim for one every 1–2 weeks. If two weeks pass without one, the scan proposes the best available candidate anyway, so the practice doesn't quietly disappear.
- **Enforcement:** the slice's files go on the human-owned list, so the file lock (Suggestion 2) keeps Claude out of it. Documentation is allowed; Claude and the tutor are not.
- **Afterwards (new in v3.0):** once the slice's tests pass, the slice counts as solved. The T2→T3 promotion is announced with its evidence (Suggestion 14), and the tutor may show one alternative design for the slice (Suggestion 13).

**Oral defense (unchanged from v1.0):** monthly, or before the exam, the tutor interviews you for 15 minutes about your own exam app's architecture: "Why this boundary? What breaks if the read model lags? Walk me through a request." It's delayed, mixed retrieval across concepts. The mastery map (Suggestion 12) is a good place to pick the topics from: concepts close to expiry, or ones that were frozen.

**Rationale:** an unplugged session measures your true independent level, which is the only way to catch the fluency illusion at the system level. (Practitioner advice like Addy Osmani's "AI-free day" is opinion, not experimental evidence.)

**Time cost:** about 1 hour every 1–2 weeks, and 15 minutes a month.

**Risks:** easy to keep declining. The two-week fallback and the monthly summary make that visible.

---

**Suggestions 12–14 are new in v3.0.** They come from comparing this design with gamified coding platforms (Boot.dev, freeCodeCamp, Codecademy, Khan Academy, Codewars, Exercism, Hyperskill). Those platforms mix two layers: an *informational* layer that shows you your own competence, and a *controlling* layer of XP, streaks, leaderboards and currency that rewards activity. The research favours the first. Rewards tied to mere activity reduced intrinsic motivation (Deci, Koestner & Ryan 1999: d = −0.40 for engagement-contingent rewards), while positive, informational feedback increased it. So v3.0 borrows only informational mechanics, under one rule: **they display the ledger and never add a number of their own.** No XP, streaks, leaderboards or currency are added.

### Suggestion 12 — The ledger mastery map

**What it is:** a generated, read-only picture of the whole ledger, rebuilt at the start of every session and after every gate that writes to the ledger. Each concept is a node, sub-skills sit under their concept, and edges show which concepts build on which (the `Prerequisites` field). Each node shows:

- the tier (T0–T4), with provisional ratings marked;
- a frozen marker, if the escape hatch was used on it;
- when it next expires ("due in 5 days", "expired"), so the map reads as a maintenance schedule, not a trophy case.

Peripheral concepts appear in a small table below the graph, with their appearance counter (for example "2 of 3") and when they fade.

**What it deliberately leaves out:** totals, percentages, "% mastered", or any score. Those would be a second number that can go up while your real skill doesn't, which is exactly how metrics get gamed.

**C# analogy:** the map is a *projection*, like a `Select` into a view model. It reads the ledger and never writes back, and notice what the projection doesn't contain: no `Sum`, no `Count`, no `Average`.

```csharp
public sealed record MapNode(
    string ConceptId, Tier Tier, bool Provisional, bool Frozen,
    int? DaysUntilDue, IReadOnlyList<string> Prerequisites);

public static IEnumerable<MapNode> Project(IEnumerable<SkillState> ledger, DateOnly today) =>
    ledger
        .Select(s => new MapNode(
            s.ConceptId, s.Tier, s.Provisional, s.Frozen,
            s.Tier == Tier.Unknown
                ? null
                : s.LastEvidence.DayNumber + s.ReviewIntervalDays - today.DayNumber,
            s.Prerequisites))
        .OrderBy(n => n.DaysUntilDue ?? int.MaxValue);   // soonest-to-expire first
```

**What you see at session start:** one line, next to the existing "cards due" reminder, for example:

```text
Ledger: 2 cards due · 1 bug hunt · 3 concepts expire within 7 days · map: ~/learning/LEDGER-MAP.md
```

**Rationale:** you can only steer your own practice if you can see where you stand. Hyperskill's knowledge map (topics connected by prerequisites), Khan Academy's unit mastery view and Exercism's concept tree all do this. Informational feedback about competence supports intrinsic motivation rather than undermining it (Deci et al.). Showing expiry dates also counters the fluency illusion: a concept you *feel* fluent in, but haven't produced for 50 days, visibly turns amber.

**Scaling:** none needed; the map shows every tier. Concepts at T4 far from expiry can be collapsed so the graph stays readable.

**Time cost:** 1–3 hours to build once, then zero per session.

**Implementation:**

- A small generator (for example a C# console app in `~/learning/tools/ledger-map/`, run with `dotnet run`) reads `skills.yaml` and `peripheral.yaml` and writes `~/learning/LEDGER-MAP.md`, containing a Mermaid graph (grouped into subgraphs by area, such as "ASP.NET Core" or "EF Core") and the peripheral table.
- The existing `SessionStart` hook runs the generator before printing the reminder line.
- The skill-ledger skill runs the generator after each ledger write, so the map is never stale after a gate.
- The file is in the private learning repo, so it renders as a diagram on GitHub, and in VS Code with a Mermaid preview extension.

**Risks:** completionism, the urge to turn every node green; mitigated by showing expiry prominently and by leaving out any total or percentage. Readability once the ledger grows past about 40 concepts; mitigated by subgraphs per area and collapsing distant T4s. Wrong prerequisite edges from the concept scan only make the map untidy; nothing gates on them.

---

### Suggestion 13 — Reveal after solving

**What it is:** once you've solved something yourself, you get to see how else it could have been solved, and you can discuss it with the tutor freely. Before you've solved it, neither is available beyond the hint ladder.

Two rules, borrowed from two platforms:

- **Codewars' rule: alternatives only after solving.** After the item's check passes, the tutor shows up to **two** alternative solutions, each with one line on when you'd choose it. Typical contrasts: a `foreach` loop versus a LINQ pipeline, `Task<List<T>>` versus `IAsyncEnumerable<T>`, a pipeline behavior versus an endpoint filter. If your solution already is the idiomatic one, the tutor says so and shows the trade-off of the next-best option instead.
- **Boot.dev's rule: post-solve conversation is free.** Once an item is solved, talking it through with the tutor is never logged as a hint and never changes the evidence. Before it's solved, every hint is still logged and makes the attempt aided, as today.

**What counts as "solved", per item:**

| Item | Solved when | Written by |
| --- | --- | --- |
| Card (Suggestion 7) | `/card-check` passes | `/card-check` |
| Placement or re-certification challenge (Suggestion 2) | The challenge's tests pass | The challenge check |
| Core and scaffolding holes (Suggestion 4) | The PR quiz is passed | `/quiz` |
| Bug hunt (Suggestion 6) | You open the sealed answer file | The hunt skill |
| Unplugged slice (Suggestion 11) | The slice's tests pass | The unplugged check |

**C# analogy:** it's like writing your own implementation of LINQ's `Chunk` and *then* opening the .NET reference source to compare. Reading the reference source first would teach you much less, because you'd be recognising instead of generating. Reading it afterwards turns your attempt into the question the reference source answers.

**Rationale:** this is the second half of productive failure: attempt first, then instruction (Sinha & Kapur). The generation effect is protected because nothing is shown before your attempt, and comparing solutions afterwards adds elaboration. Reading alternatives is still *reading*, so it never counts as evidence; only the solve itself does.

**Scaling:** at T0–T1, the tutor picks alternatives that differ in one idea at a time. At T2+, it can show alternatives that differ in design. T3/T4 items rarely come up, because those concepts aren't gated.

**Time cost:** 2–5 minutes per solved item, and always optional: you can close it and move on.

**Implementation:**

- Each gate check writes a solved marker for its item (`.solved` in the item's folder under `~/learning/sandbox/` or `~/learning/plans/<feature>/`).
- The tutor's instructions (Suggestion 9) switch from "no solution code" to "up to two alternatives, free discussion" when the active item has a solved marker.
- The tutor's `Stop` hook reads `~/learning/active-item.txt`, and skips logging for replies about a solved item.
- If an alternative uses a concept that isn't in the ledger, the tutor mentions it, and it's counted as a peripheral appearance (Foundation). It never becomes a card or a to-do on its own.

**Risks:** reading alternatives *feels* like learning, which is the fluency illusion again; that's why it never counts as evidence. Overload; that's why it's capped at two alternatives. A solved marker written by hand would unlock the tutor early; like the PR markers, that's a deliberate act and stays an honor-system matter.

---

### Suggestion 14 — Promotion notices

**What it is:** every time a gate changes the ledger, you get a short, factual notice that says what changed and which evidence caused it. It reads like a build log, not a celebration: no points, no badges, no "great job".

```text
Promotion  aspnet.minimal-api.binding   T2 → T3
Evidence   unaided varied challenge (domain: inventory), 0 hints, tests 6/6
Next       expires 2026-10-19 unless new evidence
```

The same format also explains when an attempt *didn't* change anything, so you learn what counts:

```text
No change  efcore.interceptors          T1
Why        passed with 1 hint (structural nudge): counts as aided evidence
```

**Which events produce a notice:**

- **Promotions**, from any gate: quiz, placement or re-certification challenge, card check, unplugged session.
- **Confirmed or corrected provisional ratings**, after the first quiz on a concept.
- **Unfreezing**, when you pass a real gate on a frozen concept.
- **Demotions and expiries**, in the same neutral tone, with the way back ("re-certify with a \~10-minute challenge when convenient").
- **"No change" lines** only when you'd plausibly expect a promotion, such as a passed attempt that used hints. Otherwise no line is printed, so the notices never nag.

**Milestones:** T4 (fluent) is rare, because it takes three unaided builds in different contexts plus debugging. T4 promotions are also listed under a short "Milestones" heading at the top of `~/learning/promotions.md`, as a record of what you can now do without help.

**C# analogy:** a notice is the ledger's commit message. Git doesn't congratulate you on a commit; it records what changed and why, and that record is what makes the history useful.

**Rationale:** positive feedback that is *informational* (it tells you about your competence) increased intrinsic motivation in Deci et al.'s meta-analysis, while tangible, expected rewards decreased it. In Denny et al.'s randomized study of 701 students (CHI 2018), badges tied to self-testing increased self-testing and exam scores, while points did not. A notice that names the evidence is the most informational form of recognition. It also calibrates you: you learn exactly what counts as unaided evidence.

**Scaling:** none; a notice appears whenever the ledger changes.

**Time cost:** about 30 minutes to add to the gate skills; a few seconds to read each notice.

**Implementation:**

- The skill-ledger skill formats every ledger write as a notice, so all gates share one format.
- The notice appears where the gate ran: in the PR comment for the quiz (Suggestion 5), and in the tutor session for cards, challenges, bug hunts and unplugged sessions.
- Every notice is also appended to `~/learning/promotions.md`, generated from the ledger writes and never edited by hand.

**Risks:** drifting into rewards. The guard rules are: notices are only ever triggered by evidence, never by activity or time; they are never added up into totals, counts or scores; and they never praise. If you ever catch yourself doing a card for the notice rather than the skill, that's the signal to trim the format further.

---

### The escape hatch

The workflow has to stay practical, so any gate can be skipped. But skipping is never offered, always deliberate, and always visible.

- **Hidden.** Claude is instructed never to mention or suggest bypassing a gate, including when you're frustrated. The escape hatch is documented in one place only, `~/learning/ESCAPE-HATCH.md`, and a permission rule stops Claude from reading that file, so it can't surface it by accident. (If you ask directly, Claude can only tell you where it's documented.)
- **Deliberate.** You run a specific command yourself, in your own terminal, naming the gate and writing a reason of a minimum length (proposed: 50 characters). A quick "skip" doesn't work.
- **What it does, per gate:**
  - **Merge lock:** posts the `<!-- learning-quiz: bypassed -->` marker with your reason; the check turns green but reads "Bypassed".
  - **Predict gate:** writes a bypass note that the plan-approval hook accepts in place of the sketch.
  - **File lock:** removes a file from the human-owned list for that feature.
- **Always logged.** Each use is recorded in `~/learning/bypass-log.md` with date, feature, concept, gate and reason, and the concept's tier is **frozen** until you next pass a real gate on it. The mastery map shows the frozen marker (Suggestion 12).
- **No cap.** Accountability comes from visibility: a monthly summary, shown automatically at the start of your first session in a new month, lists how often you used it, for which concepts and why.
- **No solved marker.** Bypassing a gate never marks an item as solved, so it doesn't open the post-solve reveal (Suggestion 13).

This replaces the v1.0 learning-debt list: a bypass is a logged, visible exception, not a growing to-do list. Unlike Boot.dev's gems or Duolingo's streak freezes, it can't be bought; it has to be justified in writing.

## How the Pieces Combine

**Analogy:** think of middleware in an ASP.NET Core pipeline. Each learning component is a middleware, and the concept's tier and centrality are the `HttpContext` items they all read. Familiar concepts short-circuit straight through; new, core concepts pass through every layer. The three v3.0 additions are more like logging and response headers: they report what the pipeline did without changing the route a request takes.

### The workflow, end to end

1. **Session starts.** The mastery map is regenerated, and one line shows cards due, bug hunts and concepts close to expiry.
2. **Build starts.** The concept scan runs automatically: concepts are listed, new ones rated with their prerequisites, peripheral micro-gates done, unplugged candidates flagged.
3. **T0 concepts get a primer** in the tutor session.
4. **You predict** (guided prompts, sketch or risk list, depending on tier), with the hint ladder available.
5. **Claude plans** and compares its plan with your sketch. You approve it, including the list of human-owned files. The approval is blocked if a scan or sketch is missing.
6. **Build runs in parallel.** Claude builds everything unlocked, while you write your tests, core holes and any scaffolding hole. The file lock keeps Claude out of your files.
7. **The PR opens and the quiz starts.** Passing posts the marker comment, with the ledger changes as notices. If every concept was T3+, the "not required" marker is posted instead.
8. **GitHub checks the marker** and turns `learning/quiz` green, and only then can the PR be merged, from anywhere.
9. **After the quiz:** your holes count as solved, so the tutor can show alternatives to them.
10. **After merge:** cards are generated, and bug hunts become available. Both show up automatically at the start of your next session. Each one you solve ends with a notice and, optionally, alternatives.
11. **Over time:** unplugged sessions are suggested, the oral defense runs monthly, expired unlocks ask for re-certification, and the monthly summary shows any bypasses. The map shows all of it in one place.

| SDLC stage | Components | Fires when | Blocks? |
| --- | --- | --- | --- |
| Always | Skill Ledger (1); mastery map (12); promotion notices (14) | Every gate you pass; every session start | No |
| Plan | Concept scan, primer, predict gate (3); unlock check (2); test ownership (8) | New or T0–T2 concepts | Plan approval, until the scan and sketches exist |
| Build | Human-owned holes (4), tutor (9) | Core T0–T2 concepts; scaffolding rotation | Only your files; Claude builds the rest in parallel |
| Review | Quiz and merge lock (5) | T0–T2 concepts in the PR | The merge, until a marker exists |
| After solving | Reveal after solving (13) | An item's solved marker is written | No |
| After merge | Bug hunts (6), cards (7) | T1–T2 concepts; quiz misses | No |
| Periodic | Unplugged sessions and oral defense (11), re-certification (2), monthly summary | Opportunity, schedule or expiry | No |

### Enforcement map

| Step | How it's enforced | Strength |
| --- | --- | --- |
| Run the concept scan | `UserPromptSubmit` hook injects the instruction | Soft (nudge) |
| Predict before the plan | `PreToolUse` hook on plan approval (`ExitPlanMode`) | Hard (Claude) |
| Claude stays out of your files | `PreToolUse` hook on file edits and shell writes, reading the human-owned list | Hard (Claude) |
| Fill your holes before the quiz | The quiz skill checks for open `TODO(human)` holes | Soft (skill logic) |
| Pass the quiz before merging | GitHub Action + commit status + branch ruleset | Hard (everyone) |
| Tutor doesn't hand over solutions before solving | Instructions + `Stop` hook that detects and logs long code blocks, except for solved items | Soft + detection |
| Alternatives only after solving | Solved markers written only by gate checks; the tutor reads them | Soft (skill logic) |
| Tutor can't touch the exam repo | Permission rules (allowed commands, write paths) | Hard (Claude) |
| Do your cards and hunts | `SessionStart` hook surfaces what's due | Soft (reminder) |
| Map stays current | `SessionStart` hook and every ledger write regenerate it | Automatic |
| Notices only on evidence | Only the skill-ledger skill writes notices, and only when a gate changes the ledger | Soft (skill logic) |
| Honest bypasses | Escape-hatch command logs and freezes the tier | Visible, not blocking |

### What it costs on a typical feature

- **Fully familiar feature** (all T3/T4, like your CQRS work): about 0–5 minutes.
- **One new core concept** (say, your first SignalR hub): about 45–60 minutes: a primer, guided prediction, 2–3 behavior tests, a small core hole and the quiz, while Claude builds the rest. Cards come later, outside the feature.
- **A new peripheral concept:** a 2–5 minute micro-gate on the spot.
- **v3.0 additions:** notices and the map add no time to a feature. Reading alternatives after solving is optional, at 2–5 minutes per item.

### Rollout order

The hard locks are part of the design from the start, since the goal is a workflow that doesn't depend on remembering:

1. **Phase 1, the core loop:** the ledger (1) with promotion notices (14), the concept scan (3, scan part only), the quiz and merge lock (5), and the escape hatch. This gets the most important gate, comprehension before merge, working first, together with the evidence loop that feeds the ledger. Notices belong here because they are just the format every ledger write uses.
2. **Phase 2, generation:** the predict gate (3), the file lock (2), holes and the output style (4), test ownership (8), the tutor session (9) with the reveal rule (13), and the mastery map (12), once the ledger has enough entries to be worth drawing.
3. **Phase 3, retention:** cards with scratch projects (7), bug hunts (6), unplugged suggestions and the oral defense (11), and the monthly summary. The reveal rule extends to cards and hunts automatically, since their checks write solved markers.

Each hook gets tested once when it's added: ask Claude to do the forbidden thing and confirm it's refused.

### File layout

Learning material lives outside the exam repo. The exam repo only gets the GitHub workflow and the PR comments, which is acceptable.

```
~/learning/                     # separate private git repo
  skills.yaml                   # tiered concepts (ledger), now with prerequisites
  peripheral.yaml               # peripheral concepts with counters
  LEDGER-MAP.md                 # v3.0: generated mastery map (read-only view)
  promotions.md                 # v3.0: generated notices, with a Milestones heading for T4
  active-item.txt               # v3.0: which item the tutor is working on
  bypass-log.md                 # escape-hatch uses
  ESCAPE-HATCH.md               # the only documentation of the escape hatch (Claude can't read it)
  plans/<feature>/              # scan.md, sketches, human-owned.txt, handoff.md, .solved after the quiz
  cards/                        # concept cards
  sandbox/                      # scratch projects, challenges, bug hunts; .solved per item
  tools/ledger-map/             # v3.0: the map generator
~/.claude/
  CLAUDE.md                     # soft rules: locks explained, never mention bypassing
  skills/                       # skill-ledger, concept-scan, predict, quiz, card, card-check, defend
  agents/                       # lead-engineer (tutor, with the before/after-solving rule), saboteur
  output-styles/tiered-learning.md
  settings.json                 # hooks and permission rules
<exam repo>/
  .github/workflows/learning-quiz.yml
  (branch ruleset on main, set in GitHub's settings)
```

## Recommendations

1. **Adopt the principle "delegate where competent, generate where learning."** The Anthropic, Kazemitabaar and Bastani results all converge on it, and it makes the time budget rational rather than arbitrary.
2. **Build the core loop first, hard locks included:** ledger with notices, concept scan, quiz, merge lock and escape hatch. Soft instructions stay alongside the locks to explain them, but the locks are what make the workflow independent of memory.
3. **Keep the unlock idea in its revised form:** concept-scoped, varied challenges, expiry and re-certification, core concepts only, enforced by a plan-time list of human-owned files. Challenges run in parallel with Claude's work on unlocked parts.
4. **Weight debugging** in every check (quiz questions, bug hunts), because it's the skill most eroded by AI and the one most needed to oversee AI code.
5. **Measure delayed performance, not immediate comfort.** Only unaided evidence (placement challenges, unplugged sessions, rewrites from memory) promotes a concept to T3/T4.
6. **Keep the game layer informational.** The map, the reveal and the notices only show you your own evidence. Don't add XP, streaks, leaderboards or currency on top: they reward activity, and they would give you a second number to chase.
7. **Keep learning material in `~/learning/` and `~/.claude/`.** The exam repo carries only the workflow file and the PR comments.
8. **Read the monthly summary.** The escape hatch is uncapped by design; the summary is what keeps it honest.

## Caveats

- **The evidence base is young and mostly short-term.** The Anthropic RCT had 52 participants and an immediate quiz; the authors say whether that "predicts longer-term skill development is an important question this study does not resolve." Bastani is high-school maths. Kazemitabaar studied learners aged 10–17. The MIT "cognitive debt" EEG study is preliminary and has been criticised for its sample size, reproducibility and EEG methodology. Treat the direction of the findings as solid and the exact magnitudes as uncertain.
- **The interaction-pattern clusters in the Anthropic study are tiny** (n = 2–7) and not causal.
- **Productive failure and Parsons evidence comes mostly from school, STEM and novice settings.** Transfer to a university student learning frameworks is plausible but not proven.
- **The v3.0 additions rest on indirect evidence.** The informational-feedback finding (Deci et al.) comes mostly from lab studies, and the platforms these mechanics are borrowed from have published no independent learning-outcome studies. No study has tested a mastery map, post-solve reveal or evidence notices in a solo AI-assisted workflow. They are low-cost and low-risk, which is why they're included, but judge them by whether you actually use them.
- **The SDLC playbook is aimed at enterprise teams.** Solo use means you act as product owner, engineer and reviewer; the gates still apply, but the governance parts don't.
- **Claude Code changes quickly.** Hook events, output styles and agent options have changed between versions, and Anthropic briefly deprecated output styles in October 2025 before reversing the decision. Pin down behavior by testing, not by assuming.
- **Honor-system limits remain.** No mechanism stops you from asking another chatbot to fill a `TODO(human)`, from typing a marker by hand, or from writing a solved marker yourself. The locks are reminders and encouragement; the ledger only works if it records honest evidence.

## To Verify During Implementation

| Item | Why it matters |
| --- | --- |
| Concept detection is Claude's judgment | The scan can miss a concept or a prerequisite; you need an easy way to add one |
| File-edit blocking by hooks | A bug with blocking Write/Edit was reported before; prefer the JSON `deny` output and test it |
| Shell-write coverage of the file lock | Catching every shell trick isn't realistic; confirm ordinary cases are blocked |
| Hook on plan approval (`ExitPlanMode`) | Confirm it fires in your version and that a refusal stops the approval |
| The tutor's `Stop` hook | It runs after the reply is shown, so it can detect and log, not hide; confirm it behaves as expected, and that it skips replies about solved items |
| `active-item.txt` stays accurate | If the tutor forgets to update it, the `Stop` hook checks the wrong item; confirm it's written on every switch |
| `claude --agent` flag | Confirm your Claude Code version supports starting a session as an agent |
| Branch rulesets on a private repo | Needs GitHub Pro, usually free through the Student Developer Pack |
| Comment-triggered workflow | Runs from the workflow file on `main`, so merge it first; confirm the commit status lands on the PR's latest commit |
| Launcher for two sessions | The script to open both sessions differs between macOS and Windows terminals |
| Mermaid rendering of the map | GitHub renders it natively; VS Code needs a Mermaid preview extension; confirm on both your Mac and Windows laptops |
| `SessionStart` output length | The reminder line should stay one line; confirm the generator's run time doesn't slow session start noticeably |

## Changelog: v2.0 → v3.0

**Source:** a comparison of this design with gamified coding platforms (Boot.dev, freeCodeCamp, Codecademy, Khan Academy, Codewars, Exercism, Hyperskill, Duolingo). Three of its recommendations were adopted. The others (anti-gaming cooldowns and randomized challenges, "boss fight" framing, personal bests, and a weekly evidence streak) were not.

- **New Suggestion 12, the ledger mastery map:** a generated, read-only Mermaid graph of the ledger in `~/learning/LEDGER-MAP.md`, showing tier, provisional and frozen state, prerequisites and time to expiry, with no totals or percentages. Refreshed at session start and after every ledger write.
- **New Suggestion 13, reveal after solving:** up to two alternative solutions after an item is solved, and free post-solve discussion that is never logged as a hint. Driven by solved markers written by the gate checks.
- **New Suggestion 14, promotion notices:** a factual notice with the evidence for every ledger change, including "no change" lines when a hinted attempt didn't count. Collected in `~/learning/promotions.md`, with a Milestones heading for T4.
- **Foundation:** `SkillState` gains a `Prerequisites` field; the ledger gets two read-only views.
- **Suggestion 1:** every ledger write produces a notice and refreshes the map.
- **Suggestion 2:** passing a placement or re-certification challenge triggers the reveal and a notice.
- **Suggestion 3:** the concept scan records prerequisites; the plan comparison is described as the same reveal principle.
- **Suggestion 4:** holes count as solved once the PR quiz is passed.
- **Suggestion 5:** the PR comment lists ledger changes as notices; passing writes the feature's solved marker.
- **Suggestion 6:** opening the sealed answer file marks the hunt solved and triggers the reveal.
- **Suggestion 7:** `/card-check` writes the solved marker, prints a notice and shows alternatives; the `SessionStart` line points to the map.
- **Suggestion 9:** the tutor has before/after-solving modes; the `Stop` hook skips solved items, using `active-item.txt`.
- **Suggestion 11:** unplugged slices trigger a notice and the reveal; the oral defense can draw topics from the map.
- **Escape hatch:** a bypass never writes a solved marker; the map shows frozen concepts.
- **Combination, enforcement map, costs, rollout, file layout, recommendations, caveats and items to verify** updated to match.

## Changelog: v1.0 → v2.0

**Note on unchanged sections:** the intro, TL;DR and Key Findings are carried over from v1.0 as they were. The TL;DR still describes the tutor as a subagent and mentions tool-agnostic fallbacks; the revised chapters from "The Foundation" onwards supersede it on those points.

- **Scope:** tool-agnostic alternatives removed; the design targets Claude Code only. GitHub is used only where something has to stop your own actions.
- **Enforcement:** new distinction between soft instructions, hard locks on Claude (hooks) and hard locks on everyone (GitHub).
- **Ledger (Foundation, Suggestion 1):** three-level hierarchy clarified (concept, sub-skill, untracked API detail); self-rating up to T2 with a placement challenge for T3+; provisional ratings; scaffolding tracked as concepts; peripheral concepts in a separate list with micro-gates, promotion on recurrence and fading; learning-debt column removed; freezing added.
- **Suggestion 2:** the lock works through a plan-time list of human-owned files plus a hook that refuses edits to them, explained in plain terms.
- **Suggestion 3:** now automatic: concept scan first, primer for T0, tier-specific prediction, hint ladder, and a hard gate on plan approval.
- **Suggestion 4:** scaffolding holes added (targeted rotation, random spot-checks, capped at one per feature); holes go on the human-owned list; open holes block the quiz.
- **Suggestion 5:** quiz moved from a subagent to the main session; wrong-answer handling defined; GitHub merge lock with markers; later commits stay green automatically.
- **Suggestion 6:** skipped hunts no longer create debt; hunts are surfaced at session start.
- **Suggestion 7:** automatic scratch projects with tests; runs in the tutor session; Anki export dropped.
- **Suggestion 8:** "what before how" split across T0 and T1, with a self-check when only one half is new.
- **Suggestion 9:** tutor moved from a subagent to a separate session, with its limitations and mitigations. Correction: the `Stop` hook can only detect and log code in replies, not hide it.
- **Suggestion 10:** parked; documentation kept.
- **Suggestion 11:** unplugged sessions suggested opportunistically, with a two-week fallback, counted as T2→T3 evidence and enforced by the file lock.
- **New:** the escape hatch (hidden, deliberate, logged, uncapped, with a monthly summary).
- **Combination, rollout and file layout** updated to match.

## Sources

- Anthropic, How AI assistance impacts the formation of coding skills: https://www.anthropic.com/news/AI-assistance-coding-skills
- InfoQ coverage of the Anthropic study: https://infoq.com/news/2026/02/ai-coding-skill-formation/
- Claude, The AI-Native SDLC playbook: https://claude.com/blog/the-ai-native-sdlc-playbook
- Claude Code docs: [skills](https://code.claude.com/docs/en/skills), [memory](https://code.claude.com/docs/en/memory), [hooks](https://code.claude.com/docs/en/hooks-guide), [output styles](https://code.claude.com/docs/en/output-styles), [subagents](https://code.claude.com/docs/en/sub-agents), [permissions](https://code.claude.com/docs/en/permissions)
- GitHub issue on PreToolUse blocking: https://github.com/anthropics/claude-code/issues/13744
- Limits of PreToolUse hooks: https://dev.to/aicoding-guide/block-rm-rf-with-a-claude-code-pretooluse-hook-and-know-its-limits-2992
- Output styles guide: https://thepromptshelf.dev/blog/claude-code-output-styles-complete-guide-2026/
- Dunlosky et al., effective learning techniques: https://pubmed.ncbi.nlm.nih.gov/26173288/ and https://www.kent.edu/psychology/all-study-strategies-not-created-equal-according-kent-state-researchers
- Bjork, desirable difficulties: https://www.taalhammer.com/desired-difficulties-robert-a-bjork/
- Prather et al., The Widening Gap: https://arxiv.org/abs/2405.17739
- Kazemitabaar et al., Codex and novice programmers: https://arxiv.org/pdf/2302.07427
- Kalyuga et al., The expertise reversal effect: https://www.academia.edu/4708038/The\_Expertise\_Reversal\_Effect
- Arthur et al., skill decay and retention: https://www.tandfonline.com/doi/abs/10.1207/s15327043hup1101\_3
- Productive failure replication: https://www.sciencedirect.com/science/article/pii/S0959475221000475
- Bastani et al., Generative AI can harm learning: https://bibbase.org/network/publication/bastani-bastani-sungu-ge-kabakc-mariman-generativeaicanharmlearning-2024
- OpenAI, study mode: https://openai.com/index/chatgpt-study-mode/
- CS50.ai documentation: https://github.com/cs50/cs50.readthedocs.io/blob/main/cs50.ai.md
- Harvard Magazine on CS50 and AI: https://www.harvardmagazine.com/node/84551
- Instruction dilution in educational AI: https://blog.stephenturner.us/p/ai-in-data-science-education
- Study mode first impressions: https://leonfurze.com/2025/07/30/first-impressions-of-chatgpts-study-mode/
- Addy Osmani, Beyond the 70%: https://addyo.substack.com/p/beyond-the-70-maximizing-the-human
- Parsons problems: https://repository.gatech.edu/handle/1853/59890, https://dl.acm.org/doi/fullHtml/10.1145/3411764.3445292 and https://dl.acm.org/doi/abs/10.1145/3571785.3574127

**Added in v3.0:**

- Deci, Koestner & Ryan (1999), rewards and intrinsic motivation meta-analysis: https://leeds-faculty.colorado.edu/dahe7472/deci%201999.pdf
- Denny et al. (CHI 2018), badges and learning outcomes: https://dl.acm.org/doi/10.1145/3173574.3173885
- Hyperskill knowledge map: https://hyperskill.org/knowledge-map
- Khan Academy unit mastery: https://support.khanacademy.org/hc/en-us/community/posts/115001845151-Update-May-2018-New-Unit-Mastery-beta-testing
- Exercism, unlocking exercises: https://exercism.org/docs/building/product/unlocking-exercises
- Codewars, solutions after solving: https://docs.codewars.com/concepts/kata/solutions/
- Boot.dev, the Boots tutor and its cost before solving: https://www.boot.dev/lessons/e4fac74c-9d67-41ad-a85c-c579cb3ad76f
- Codecademy, how its AI Learning Assistant handles persistent learners: https://www.codecademy.com/resources/blog/behind-the-build-ai-learning-assistant
