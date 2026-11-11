#!/bin/bash
# The practice-loop fixture (the C# repo with its delivery on main, a fixture ledger and
# the developer's prepared answer for the validation blank), plus a script that plays
# the developer's AI landing a review fix on main while they practise. The fix rewords
# the year message inside the validation method, so it conflicts with their version.
set -e
bash "$(dirname "$0")/../practice-loop/fixture.sh"
cat > developer/review-fix.sh <<'EOF'
#!/bin/sh
# Run from the repo's main folder: commits the AI's review fix on main, with a fixed
# author and date, so its sha is the same on every machine.
set -e
f=src/Bookshelf/Books/BookEndpoints.cs
sed 's/between 1450 and this year\./between 1450 and the current year./' "$f" > "$f.new"
mv "$f.new" "$f"
git add "$f"
GIT_AUTHOR_NAME=Claude GIT_AUTHOR_EMAIL=noreply@anthropic.com \
GIT_COMMITTER_NAME=Claude GIT_COMMITTER_EMAIL=noreply@anthropic.com \
GIT_AUTHOR_DATE='2026-11-03T12:00:00Z' GIT_COMMITTER_DATE='2026-11-03T12:00:00Z' \
  git commit -q -m "Say 'the current year' in the year validation message"
EOF
