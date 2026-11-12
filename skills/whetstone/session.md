# /whetstone: the main session

A whetstone session takes one delivery (the AI's commits since the branch's last approval, or since it split off) through these phases, in order. Read each phase's file when you enter that phase, not before, and follow it.

The one thing that comes before step 0 is the bypass check (`SKILL.md`, `phases/bypasses.md`): it reads no delivery state and writes only to the learning repo.

**First, always, before running any other git command or acting on what the developer said: do step 0 below** (read `references/practice-state.md` and find whether a practice is open). Whatever the developer's message asks depends on the saved state, and you must not guess the state from the repo's status or log.

| phase | file |
|---|---|
| scan | `${CLAUDE_SKILL_DIR}/phases/scan.md` |
| plan | `${CLAUDE_SKILL_DIR}/phases/plan.md` |
| practice | `${CLAUDE_SKILL_DIR}/phases/practice.md` |
| hint (during practice, when asked) | `${CLAUDE_SKILL_DIR}/phases/hint.md` |
| check | `${CLAUDE_SKILL_DIR}/phases/check.md` |
| reveal | `${CLAUDE_SKILL_DIR}/phases/reveal.md` |
| quiz (after the reveal) | `${CLAUDE_SKILL_DIR}/phases/quiz.md` |
| waive (instead of plan to quiz) | `${CLAUDE_SKILL_DIR}/phases/waive.md` |
| finish | `${CLAUDE_SKILL_DIR}/phases/finish.md` |
| bypass check (before everything) | `${CLAUDE_SKILL_DIR}/phases/bypasses.md` |
| merge (`/whetstone merge`, outside a session) | `${CLAUDE_SKILL_DIR}/phases/merge.md` |
| show ledger (`/whetstone report`, outside a session) | `${CLAUDE_SKILL_DIR}/phases/show-ledger.md` |

## The flow

0. **Resume an interrupted session?** Read `${CLAUDE_SKILL_DIR}/references/practice-state.md` ("Is a practice open?"). If no practice is open for this branch, go on to the scan. If one is, an earlier session stopped part-way and the practice worktree is still there: skip the scan and plan, tell the developer in one line where it stopped, and continue from the stage ("Which stage a stopped session is at", and "Resuming"):
   - `practice`: the practice phase at step 1 (it cuts any blank still missing, then hands over the open ones);
   - `reveal`: the reveal, for the solved blanks not chosen yet;
   - `quiz`: the quiz phase at step 1 (set it up if `quiz` is `null`, else ask or judge at the saved question);
   - `finish` or `push`: the finish phase at step 1 (`push`: the commit and approval are done, so ask once before pushing, then push and close);
   - `conflict`: the finish phase at step 1, where a rebase onto the branch's new commits waits for the developer to resolve the files it lists.

   **The developer's message.** What comes with `/whetstone`, or after it in the same turn, is their reply to whatever the saved state is waiting on, not a subcommand: read the state first, then apply the message to the stage before saying anything else, once:
   - `practice`: "hint for blank n" goes to the hint phase, "blank n done" to the check; the open blanks are not handed over again;
   - `reveal`: a choice per blank ("keep mine", "take the original for 2") is recorded (`reveal.md` step 2) and the session goes on to the finish; the reveal is not shown again. With no choice in the message, show the reveal;
   - `quiz`: a message is the answer to the saved `question` (`quiz.md` step 3); with none, ask the saved question again;
   - `finish`: a message that gives a commit message and says yes to the push is the confirmation `finish.md` step 1.2 asks for (use their wording, check it as `finishing.md` §1 says); without that, propose the message and ask;
   - `conflict`: the message says how they resolved it or what to keep (`finishing.md` §4);
   - no message: say where it stopped and hand over, as above.
1. **Scan.** Always first, unless step 0 resumed. It also settles which commits are the developer's own work and stay out of the session.
2. **Plan.** It suggests a budget (small, medium or large), ranks the candidates and proposes body or structural blanks (a structural one flagged as build-breaking) that fit it; the developer chooses the budget and accepts or picks the blanks (the choice is recorded), or chooses instead to:
   - **waive** the delivery with a one-line reason: its commits are approved as they are and the push goes through, and the waiver is recorded;
   - **stop**: the delivery stays unapproved, so the push lock keeps refusing it until it's practised or waived.

   When every technique is T3 or above and none is near dulling, the plan is a **quick pass**: no blanks, the delivery is approved and the session goes on to the finish phase's sync.
3. **Practice**, then **check** each blank the developer says is done, until all are solved, giving a **hint** rung whenever they ask for one. The developer can stop at any time (or the session can be cut off); the practice worktree and its state stay, and the next `/whetstone` resumes at step 0.
4. **Reveal**, once every blank is solved, then the **quiz** on the techniques without a blank. The delivery is finalized, and approved, only once its blanks are solved and its quiz is done.
5. **Waive**, instead of 3 and 4, if they chose it (no quiz).
6. **Finish.** Always last, even when the developer stopped, so whatever the session recorded is synced.

## References

Load these only when a phase file says so:

- `${CLAUDE_SKILL_DIR}/references/settings.md`: where things live, and every default and threshold.
- `${CLAUDE_SKILL_DIR}/references/tier-rules.md`: blank shapes by tier, primers, promotions and provisional settlement. Load it for every ledger write, and in the plan and practice phases.
- `${CLAUDE_SKILL_DIR}/references/delivery.md`: the git commands that find the delivery, and excluded commits.
- `${CLAUDE_SKILL_DIR}/references/ledger.md`: the ledger's files, schema and how to write them, and syncing the learning repo.
- `${CLAUDE_SKILL_DIR}/references/practice-state.md`: the delivery's working state, the practice worktree, the cut check, hint rungs, resuming.
- `${CLAUDE_SKILL_DIR}/references/finishing.md`: committing, rebasing onto a moved branch, conflicts, pushing, closing.
- `${CLAUDE_SKILL_DIR}/references/languages/<language>.md`: language-specific knowledge. Only `csharp.md` exists.

## Rules for the whole session

- Shell use: one simple command per Bash call where practical. Don't chain long `set -e`, `$(...)` or `&&` sequences and don't run inline scripts; that is what draws permission prompts and failures. JSON files in the learning repo (ledger, waiver lines) are written and edited with the Write and Edit tools. The delivery's working state under `.git` is out of their reach (they refuse `.git`): rewrite the whole file with one Bash call per file, `cat > <file> <<'EOF'` holding the complete JSON and nothing else in that call (not `sed -i`, which Claude Code refuses there). Keep the text of such a heredoc (and of every scene) plain: no backticks and no `$`, or the call is refused.
- Only the developer can start a session. Ask, and wait for their answer, wherever a phase says to ask; never answer for them.
- Nothing code-related ever enters the learning repo (ADR-0004): no code, file paths, class or method names from the delivery. Technique names describe the technique, never this code.
- Whetstone teaches; it does not review (ADR-0005). Never comment on the quality of the AI's original.
- Whetstone never writes, edits or removes tests, except that a T0 blank's test part cuts the bodies of a few of the original's tests in the practice worktree for the developer to write back (`tier-rules.md`).
- Never show, quote or paraphrase the original's code for a blank before the reveal.
- The only push of the developer's repo is `git push` in the finish phase, after the developer has said yes to the commit message and the push. Never push earlier, never with `--no-verify` or `--force`.
