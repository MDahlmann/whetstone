# /whetstone: the main session

A whetstone session takes one delivery (the AI's commits since the branch's last approval, or since it split off) through these phases, in order. Read each phase's file when you enter that phase, not before, and follow it.

**First, always, before running any other git command or acting on what the developer said: do step 0 below** (read `references/practice-state.md` and find whether a practice is open). The developer's message is applied to the saved state, so read the state, not the repo's status or log.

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

## The flow

0. **Resume an interrupted session?**
   1. Read `${CLAUDE_SKILL_DIR}/references/practice-state.md` ("Is a practice open?"). If no practice is open for this branch, go on to the scan.
   2. If one is open, skip the scan and plan, tell the developer in one line where it stopped, and continue from the stage ("Which stage a stopped session is at", "Resuming"):
      - `practice`: the practice phase at step 1;
      - `reveal`: the reveal, for the solved blanks not chosen yet;
      - `quiz`: the quiz phase at step 1;
      - `finish` or `conflict`: the finish phase at step 1;
      - `push`: the finish phase at step 1, where the commit and approval are done, so ask once before pushing, then push and close.
   3. The message that came with `/whetstone`, or after it in the same turn, is the developer's reply to whatever the saved state waits on, not a subcommand. Apply it to the stage once, before saying anything else:
      - `practice`: "hint for blank n" goes to the hint phase, "blank n done" to the check, and the open blanks are not handed over again;
      - `reveal`: a choice per blank ("keep mine", "take the original for 2") is recorded (`reveal.md` step 2) and the session goes on to the finish without showing the reveal again; with no choice in the message, show the reveal;
      - `quiz`: the message is the answer to the saved `question` (`quiz.md` step 3); with none, ask the saved question again;
      - `finish`: a message that gives a commit message and says yes to the push is the confirmation `finish.md` step 1.2 asks for (use their wording, check it as `finishing.md` §1 says); otherwise propose the message and ask;
      - `conflict`: the message says how they resolved it or what to keep (`finishing.md` §4);
      - no message: say where it stopped and point to the practice notes, as above.
1. **Scan.** Always first, unless step 0 resumed. It also settles which commits are the developer's own work and stay out of the session.
2. **Plan.** The developer chooses a budget and accepts or picks the proposed blanks, or instead:
   - **waive** the delivery (`waive.md`);
   - **stop**: the delivery stays unapproved, so the push lock keeps refusing it until it's practised or waived.

   When nothing needs practising, the plan offers a **quick pass** (`plan.md` step 2) instead; taken, it has no blanks and goes straight to the finish phase's sync; declined, the plan goes on with touch-ups.
3. **Practice**, then **check** each blank the developer says is done, until all are solved, giving a **hint** rung whenever they ask. When the developer stops or the session is cut off, the practice worktree and its state stay, and the next `/whetstone` resumes at step 0.
4. **Reveal**, once every blank is solved, then the **quiz** on the techniques without a blank. The delivery is approved after the quiz (`finishing.md` §5).
5. **Waive**, instead of 3 and 4, if they chose it (no quiz).
6. **Finish.** Always last, even when the developer stopped, so whatever the session recorded is synced.

## References

Load these when a phase file says so:

- `${CLAUDE_SKILL_DIR}/references/settings.md`: where things live, and every default and threshold.
- `${CLAUDE_SKILL_DIR}/references/tier-rules.md`: blank shapes by tier, primers, promotions and provisional settlement.
- `${CLAUDE_SKILL_DIR}/references/delivery.md`: the git commands that find the delivery, and excluded commits.
- `${CLAUDE_SKILL_DIR}/references/ledger.md`: the ledger's files, schema and how to write them, and syncing the learning repo.
- `${CLAUDE_SKILL_DIR}/references/practice-state.md`: the delivery's working state, the practice worktree, the cut check, resuming.
- `${CLAUDE_SKILL_DIR}/references/finishing.md`: committing, rebasing onto a moved branch, conflicts, pushing, closing.
- `${CLAUDE_SKILL_DIR}/references/languages/<language>.md`: language-specific knowledge. Only `csharp.md` exists.

## Rules for the whole session

- Shell use: one simple command per Bash call where practical. Don't chain long `set -e`, `$(...)` or `&&` sequences and don't run inline scripts; that is what draws permission prompts and failures. JSON files in the learning repo (ledger, waiver lines) are written and edited with the Write and Edit tools. The delivery's working state under `.git` is out of their reach (they refuse `.git`): rewrite the whole file with one Bash call per file, `cat > <file> <<'EOF'` holding the complete JSON and nothing else in that call (not `sed -i`, which Claude Code refuses there). Keep the text of such a heredoc (and of every scene) plain: no backticks and no `$`, or the call is refused.
- Only the developer can start a session. Wherever a phase says to ask, ask and wait for the developer's answer; never answer for them.
- The learning repo holds no code from the delivery: never put code, file paths, class or method names in it. Technique names describe the technique, not this code.
- Whetstone teaches; it does not review. Say nothing about the quality of the AI's original.
- Never write, edit or remove tests. The one exception: a T0 blank's test part cuts the bodies of a few of the original's tests in the practice worktree for the developer to write back (`tier-rules.md`).
- Never show, quote or paraphrase the original's code for a blank before the reveal.
