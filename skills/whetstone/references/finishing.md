# Reference: committing, rebasing, pushing and closing

How the developer's version ships. `<wt>` is the practice worktree, `<original>` the AI's tip, `<branch>` the delivery's branch (all in `delivery.json`; see `practice-state.md`). Run git for the worktree as `git -C "<wt>" ...`. Use plain git and `approve.sh`.

## 1. The commit message

One neutral line in the repo's usual style, saying what the change does to the code ("Validate new books with a local helper"). It **never mentions whetstone, the marker word, practice, blanks, learning or the AI**, in any case. Check it before committing: if `printf '%s' "<message>" | grep -qiE 'whetstone|<WORD>'` matches, or it talks about the practice, blanks or learning, reword it. The developer may edit it. Show it and ask once (`phases/finish.md`).

## 2. Prepare the files

Do this only when every blank is `mine` or `original`:

1. **Only the blanks' files go in the commit** (the tests stay the original's): `git -C "<wt>" diff --name-only <original>` must list only files that hold a blank. Restore any other file with `git -C "<wt>" checkout <original> -- <file>`.
2. **Take the original** where chosen: for each file whose blanks are all `original`, `git -C "<wt>" checkout <original> -- <file>`. In a file that also holds a blank the developer keeps (`mine`), leave the file and that blank as they are; instead, with the Edit tool, put the original's code back into the place of each blank chosen as `original`, exactly as the original has it, and nowhere else.
3. **Take the markers out**: delete every line that is only `// <WORD> <n>` (or `# <WORD> <n>`), and any such comment at the end of a line of code. Then `grep -rnE '(^|[^A-Za-z0-9_])<WORD> [0-9]+' <the files from step 1>` must find nothing.
4. **A repair never ships its bug.** If the delivery has a repair blank (`kind` `repair`) and any of them is `mine`, run the original's tests on the prepared tree as the language reference says, before committing. If any fails (or they can't run now), commit nothing: tell the developer, leave everything as it is, and go to the sync. A repair taken as `original` already has the original's code (step 2); no repair is ever committed while its blank is `open`.

## 3. Commit

First `git add` the new source files the developer wrote for a structural blank they kept (`mine`; see `git -C "<wt>" status --porcelain` for `??` lines; never build output, and nothing for a blank that took the original). Then `git -C "<wt>" commit -q -a -m "<message>"` (build output is untracked and never goes in). Whetstone adds no file of its own: no adapter, stub or glue. Set `practiced` to `git -C "<wt>" rev-parse HEAD`. If nothing differs from the original (every blank took the original), there is nothing to commit: say so, `practiced` is the original, and the original itself is approved and pushed.

## 4. The branch moved while they practised

`tip=$(git rev-parse refs/heads/<branch>)`. If `tip` is `<original>` or already contains `practiced`, go on to step 5.

- If `git merge-base --is-ancestor <original> <tip>` fails, the branch was rewritten (for example reset): their version is safe in the practice worktree and nothing on the branch changed. Tell them that, and stop here (end the session at the sync).
- Otherwise new commits landed (a review fix from their AI, say). Their commit goes on top of them, and the new commits ship with it and are approved with it; tell the developer in one line which commits those are (`git log --oneline <original>..<tip>`). If `practiced` is `<original>`, there is nothing to rebase: `practiced` is `tip`. Else:

  ```
  git -C "<wt>" rebase -q --onto <tip> <original>
  ```

  Where the new commits changed a file whose blank took the original, the new version ships.

### A conflict

If the rebase stops with conflicts, set `rebase_onto` to `<tip>` in `delivery.json`; nothing on the branch has changed. The conflicted files are `git -C "<wt>" diff --name-only --diff-filter=U`; name them with their blanks (the blanks whose `file` it is). Walk the developer through it, one file at a time:

1. Show what the new commits changed there (`git diff <original>..<tip> -- <file>` in the main folder; the original's code may be shown now, since the reveal is done) and the conflict in the worktree's file.
2. Explain the rule: the new version is the original that counts. Their version stays only where it still does what the new version does; otherwise they bring the new behaviour into their code, or take the new version for that part.
3. They resolve it in the practice worktree and take out the conflict markers (`<<<<<<<`, `=======`, `>>>>>>>`). Offer to make an edit only when they tell you exactly what to keep. Never decide for them.
4. When they say it is resolved, check that no marker is left (`grep -nE '^(<<<<<<< |=======$|>>>>>>> )' <file>`; if one is, tell them which file), then `git -C "<wt>" add -- <files>` and continue: `GIT_EDITOR=true git -C "<wt>" rebase --continue`. If nothing is staged (`git -C "<wt>" diff --cached --quiet HEAD` succeeds), their resolution is exactly the new version, so there is nothing of theirs to commit: `git -C "<wt>" rebase --skip`, and the new tip itself is approved.
5. Clear `rebase_onto`, set `practiced` to `git -C "<wt>" rev-parse HEAD`.

If they stop here, the rebase stays in the practice worktree and the next `/whetstone` resumes at this step (stage `conflict`).

## 5. Move the branch and approve

Move `<branch>` to `practiced`:

- If the branch is checked out in a worktree (`git worktree list --porcelain`: the `worktree` line above `branch refs/heads/<branch>`), run `git -C "<that worktree>" merge -q --ff-only <practiced>`. If it fails because local changes are in the way, tell the developer: their commit is safe in the practice worktree; they clear the way and you run this again. Go to the sync.
- Otherwise `git update-ref refs/heads/<branch> <practiced> <tip>`.

Record the approval only once the quiz is done (`delivery.json` `quiz.status` is `done`); until then record nothing. Then, from the main folder: `sh "${CLAUDE_SKILL_DIR}/scripts/approve.sh" record <practiced> <branch>`. Set `practiced` in `delivery.json` if not set yet.

## 6. Push, only after the developer's yes

Asked once in `phases/finish.md` step 1.2; push only after an explicit yes. The remote is `git config --get branch.<branch>.remote`; if unset, `origin` and add `-u` (if there is no `origin`, tell the developer there is no remote to push to). Then:

```
git push -q [-u] <remote> refs/heads/<branch>:refs/heads/<branch>
```

If it fails, relay the reason: the commit and approval stand, so they can push themselves later. The push goes through the push lock like any other; if the lock refuses, that is a bug in the approval: say so.

## 7. Close

Only when `practiced` is set and `git -C "<wt>" diff --quiet HEAD` succeeds (no uncommitted tracked change; if not, tell the developer and leave everything). Then `git worktree remove --force "<wt>"` (untracked build output goes with it), `git worktree prune`, remove the practice notes and the reveal's copies of the original (`rm -rf "<wt>.md" "<wt>.reveal"`, `practice-state.md` "Practice notes") and remove the delivery's state directory. Say the practice worktree and its notes are removed.
