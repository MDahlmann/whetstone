# Phase: quiz

A short check, answered from memory, on the techniques of the delivery the developer did not write a blank for. Its only effect on a tier is promoting T0 to T1 (`tier-rules.md` section 4). It is feedback, not an exam: never grade, rank or demote. Runs after the reveal and before the finish, and only for a delivery that was practised (a waived delivery has no quiz). Read `${CLAUDE_SKILL_DIR}/references/tier-rules.md` and `${CLAUDE_SKILL_DIR}/references/ledger.md` before step 4. The numbers are in `settings.md` ("Quiz"). The quiz's state is the `quiz` object in `delivery.json` (`practice-state.md`); rewrite it on every change.

1. **Set it up**, only when `quiz` is `null`:
   - **The questions' techniques**: the delivery's `techniques` in `delivery.json` that no blank in `blanks` has (the developer wrote those). Drop any whose ledger file is missing.
   - **Their order**: ranking order. HOOK (ticket #9 owns ranking, with repairs weighted and provisional techniques raised by misses): until the ranking exists, keep the order of `techniques`.
   - **How many**: the quiz length for the delivery's budget size (`settings.md`), never more than 5, at most one question per technique; so cut the ordered list to that length. HOOK (#9 records the budget size in the plan): until it does, use the medium length.
   - If no technique is left, set `quiz` to `{"status": "done", "techniques": [], "next": 0, "started": null, "asking": null, "question": null}`, tell the developer in one line there is nothing to quiz, and return to `session.md`.
   - Else tell them in two lines: how many questions, that they answer from memory (no looking it up, no running code), that it has its own time limit (`settings.md`) apart from the budget, and that a miss gets one follow-up. Set `quiz` to `{"status": "open", "techniques": ["<name>", ...], "next": 0, "started": <now>, "asking": null, "question": null}`; `<now>` is `date -u +%s`.

2. **Ask the next question**, when `asking` is `null`. First check the clock (`date -u +%s` minus `started`): at or past the time limit, go to step 5. Else take `techniques[next]`.
   - One question about that technique, in the context of how the delivery uses it, answerable in a sentence or two from memory: what it is for, why it was done this way, what happens if it is left out, how it fails. Aim at understanding, not at names of API members. Do not show the delivery's code, and do not give the answer away in the question.
   - Set `asking` to `question` and `question` to the question in one plain line (no quotes, backslashes, backticks or `$`), then ask it and stop and wait. One question at a time.

3. **Judge the answer**: the developer's reply (the message after `/whetstone`, or the next one) answers `question`. It passes when it shows they understand the point, in their own words; a different way of putting it is fine. Judge the idea, never the wording. If they say they don't know, it is a miss.
   - **Pass** (`asking` is `question`): say so in one line (add one sentence if it helps). Go to step 4 with `passed`.
   - **Miss** (`asking` is `question`): explain the point in a few plain sentences, never grading them, then ask one follow-up on the same point, a simpler question that tests the explanation. Set `asking` to `followup` and `question` to it, and wait.
   - **Follow-up answered** (`asking` is `followup`), right or wrong: say what the right answer was in a sentence, no more questions on this technique. The question still counts as a miss, since the first answer decided it. Go to step 4 with `missed`.

4. **Record the result** for `techniques[next]` in its ledger file, as `ledger.md` says:
   - `passed`: append one evidence item of kind `quiz`, then apply `tier-rules.md` section 4 and announce a tier change as a notice with its evidence.
   - `missed`: if the technique is provisional, append one entry to its `misses` list (`ledger.md`). Otherwise record nothing. Never touch the tier on a miss.
   - Nothing about the question or the answer is written to the ledger beyond those two items (ADR-0004).

   Then set `next` to `next + 1` and `asking`/`question` to `null`. If `next` equals the number of techniques, go to step 5; else go to step 2.

5. **Close the quiz**: set `status` to `done`. If the time ran out, say so in one line; the questions not asked count for nothing, good or bad. Tell the developer in one line how many they passed. Return to `session.md`, which goes on to the finish. The delivery is finalized only now; nothing is approved before (`finishing.md` section 5).

If the developer says they want to stop the quiz, leave `status` `open` as it is and return to `session.md`; the next `/whetstone` resumes it at the saved question. The time limit keeps running from `started`.
