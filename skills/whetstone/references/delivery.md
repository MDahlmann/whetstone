# Reference: finding the delivery

The delivery is the commits on the current branch since its last approval, or since it split off from the default branch if it has none. Commits already on a remote are never part of it. Run everything from inside the repo (the main folder). `<scripts>` is `${CLAUDE_SKILL_DIR}/scripts`.

## The branch

```
git symbolic-ref -q --short HEAD
```

No output means a detached HEAD: tell the developer to check out the delivery's branch, and stop.

## The commits

The default branch is what `git symbolic-ref -q --short refs/remotes/origin/HEAD` names (drop the `origin/`), else a local `main` or `master`, else `git config --get init.defaultBranch`. On a feature branch (current branch is not the default and `refs/heads/<default>` exists) the delivery also stops at the default branch.

```
sh "<scripts>/approve.sh" list --reverse --format='%H%x09%h %s (%an <%ae>, %ad)%x09%(trailers:key=Co-authored-by,valueonly,separator=%x3B )' [^refs/heads/<default>]
```

Add the `^refs/heads/<default>` argument only on a feature branch. `approve.sh list` already leaves out everything on a remote and everything an approval covers (it ignores approvals whose commit no longer exists, exactly as the pre-push hook does). The output is the delivery, oldest first: full sha, short sha with subject, author, date, and any `Co-authored-by` trailers, tab-separated.

- **No output: there is no delivery** (everything is approved or already pushed). Say so and end the session; there is nothing to finish.
- **Delivery id**: `<branch>@<short sha of HEAD>`, for example `main@af942ae` (`git rev-parse --short HEAD`).
- **Original**: the delivery's last commit, the AI's tip as committed.

## The delivery's changes (for the scan)

Only the commits that are not excluded:

```
git show --stat -p --format='commit %H%nAuthor: %an <%ae>%nDate: %ad%n%n    %s%n' --date=short <sha> [<sha> ...]
```

## Excluded commits

A delivery can hold commits the developer wrote by hand. They stay part of the delivery (they are approved and pushed with it) but produce no techniques, blanks, evidence or appearances. Only the developer decides which they are; the decision is stored as `excluded` (full shas) in the delivery's working state, `delivery.json` (see `practice-state.md`). Each scan replaces the list with the developer's latest answer. Drop any excluded sha that is no longer in the delivery. A sha that isn't a commit of the delivery can't be excluded; check with the developer.

If every commit is excluded, the delivery is all the developer's own work: say so, point them to `/whetstone approve`, and end the session; there is nothing to finish.
