#!/bin/sh
# Builds a saved whetstone session state, for cases that start just before ONE
# developer message. Run it in the eval workspace (the case's fixture.sh does).
#
#   mid-session.sh <state> [rung]
#
# It builds the fixture C# repo with its delivery on main (fixtures/csharp-delivery.sh),
# then the ledger and working state an earlier session would have left, written by
# hand in the formats of skills/whetstone/references/{ledger,practice-state}.md.
# Blank 1 is the body of the validation method (technique "Request validation in
# ASP.NET Core"); the developer's prepared answers are in developer/ (hidden from git).
#
#   scanned    scan done and ledger updated; no practice yet, no delivery state
#   cut        practice worktree open, blank 1 cut and open (hint rung <rung>, default 0)
#   filled     as cut, and the developer has filled blank 1 in the worktree
#   solved     filled, blank 1 solved and its freehand evidence recorded (stage reveal)
#   quiz       as solved, "keep mine" chosen, and the quiz open on two techniques (xUnit, an earned T0, and
#              concurrent collections, an earned T2), the first question asked and waiting (stage quiz)
#   chosen     as solved, "keep mine" chosen at the reveal (stage finish)
#   moved      as chosen, and the AI landed a review fix on main (reworded year message)
#   conflict   as moved, the developer's commit made and rebased onto the fix: the
#              rebase waits in the worktree on a conflict in blank 1's file (stage conflict)
#   rewritten  as chosen, and the AI amended its last commit, so main was rewritten
#   two        an interrupted session: blank 1 filled and solved after hint rung 1
#              (aided evidence), blank 2 (the repository's Add method) cut and open
#   repaired   a repair: blank 1 is the validation method with one planted bug (kind repair),
#              which the developer has fixed in the practice worktree (the code is the original's;
#              the marker is still above the method). The technique is given by TECH_TIER and
#              TECH_PROVISIONAL, and carries two earlier freehand items from other deliveries
#              (no repair among them)
#
# Optional environment: TECH_TIER (default T1) and TECH_PROVISIONAL (default true) set
# the tier and provisional flag of the blank's technique in the ledger.
set -e
state=$1
rung=${2:-0}
case "$state" in scanned|cut|filled|solved|quiz|chosen|moved|conflict|rewritten|two|repaired) ;;
  *) echo "usage: mid-session.sh <scanned|cut|filled|solved|quiz|chosen|moved|conflict|rewritten|two|repaired> [rung]" >&2; exit 2 ;; esac

here=$(cd "$(dirname "$0")" && pwd)
sh "$here/csharp-delivery.sh" . main
root=$(pwd)
today=$(date -u +%F)
repo=$(basename "$root")

# --- The developer's prepared answers (hidden from git) ---

mkdir -p developer
# A working alternative to the original's if-statements: a local helper function.
cat > developer/validate-body.txt <<'EOF'
        var errors = new Dictionary<string, string[]>();

        void Require(bool ok, string field, string message)
        {
            if (!ok)
            {
                errors[field] = [message];
            }
        }

        Require(!string.IsNullOrWhiteSpace(input.Title), "title", "A title is required.");
        Require(!string.IsNullOrWhiteSpace(input.Author), "author", "An author is required.");
        Require(input.Year >= 1450 && input.Year <= DateTime.UtcNow.Year, "year", "The year must be between 1450 and this year.");

        return errors;
EOF
cat > developer/add-body.txt <<'EOF'
        var id = Guid.NewGuid();
        var created = new Book(id, book.Title!, book.Author!, book.Year);
        _books.TryAdd(id, created);
        return created;
EOF
printf 'developer/\n' >> .git/info/exclude

# --- The ledger after the scan ---

evidence1=''
if [ "$state" = solved ] || [ "$state" = quiz ] || [ "$state" = chosen ] || [ "$state" = moved ] || [ "$state" = conflict ] || [ "$state" = rewritten ]; then
  evidence1="{\"date\": \"$today\", \"kind\": \"freehand\", \"repo\": \"$repo\", \"delivery\": \"main@af942ae\", \"rung\": 0}"
elif [ "$state" = two ]; then
  evidence1="{\"date\": \"$today\", \"kind\": \"aided\", \"repo\": \"$repo\", \"delivery\": \"main@af942ae\", \"rung\": 1}"
fi
if [ "$state" = repaired ]; then
  evidence_block="  \"evidence\": [
    {\"date\": \"2026-10-01\", \"kind\": \"freehand\", \"repo\": \"$repo\", \"delivery\": \"main@1111111\", \"rung\": 0},
    {\"date\": \"2026-10-15\", \"kind\": \"freehand\", \"repo\": \"$repo\", \"delivery\": \"main@2222222\", \"rung\": 0}
  ],"
elif [ -n "$evidence1" ]; then
  evidence_block="  \"evidence\": [
    $evidence1
  ],"
else
  evidence_block='  "evidence": [],'
fi

cat > learning/ledger/index.json <<'EOF'
{
  "techniques": [
    {"name": "ASP.NET Core minimal APIs", "aliases": ["Minimal API endpoints"], "area": "ASP.NET Core"},
    {"name": "Dependency injection in ASP.NET Core", "aliases": ["DI", "Service registration"], "area": "ASP.NET Core"},
    {"name": "C# records", "aliases": [], "area": "C#"},
    {"name": "Integration testing with WebApplicationFactory", "aliases": ["ASP.NET Core integration testing"], "area": "Testing"},
    {"name": "Request validation in ASP.NET Core", "aliases": [], "area": "ASP.NET Core"},
    {"name": "Repository pattern", "aliases": [], "area": "Design patterns"},
    {"name": "Concurrent collections", "aliases": [], "area": "Concurrency"},
    {"name": "Unit testing with xUnit", "aliases": [], "area": "Testing"}
  ]
}
EOF
cat > learning/ledger/asp-net-core/request-validation-in-asp-net-core.json <<EOF
{
  "name": "Request validation in ASP.NET Core",
  "tier": "${TECH_TIER:-T1}",
  "provisional": ${TECH_PROVISIONAL:-true},
  "claimed": "$today",
  "prerequisites": ["ASP.NET Core minimal APIs"],
$evidence_block
  "appearances": []
}
EOF
mkdir -p learning/ledger/concurrency learning/ledger/design-patterns
for t in "concurrency/concurrent-collections:Concurrent collections" "testing/unit-testing-with-xunit:Unit testing with xUnit"; do
  printf '{
  "name": "%s",
  "tier": "T1",
  "provisional": true,
  "claimed": "%s",
  "prerequisites": [],
  "evidence": [],
  "appearances": []
}
' "${t#*:}" "$today" > "learning/ledger/${t%%:*}.json"
done
if [ "$state" = quiz ]; then
  # The quizzed techniques: an earned T0 and an earned T2.
  sed -i -e 's/"tier": "T1"/"tier": "T0"/' -e 's/"provisional": true/"provisional": false/' learning/ledger/testing/unit-testing-with-xunit.json
  sed -i -e 's/"tier": "T1"/"tier": "T2"/' -e 's/"provisional": true/"provisional": false/' learning/ledger/concurrency/concurrent-collections.json
fi
cat > learning/ledger/design-patterns/repository-pattern.json <<EOF
{
  "name": "Repository pattern",
  "tier": "T1",
  "provisional": true,
  "claimed": "$today",
  "prerequisites": ["Dependency injection in ASP.NET Core"],
  "evidence": [],
  "appearances": []
}
EOF
( cd learning && git add -A && git -c user.name="Dana Developer" -c user.email=dana@example.invalid commit -q -m "Scan results" )

# --- The delivery's working state ---

scaffold=$(git rev-list --max-parents=0 HEAD)
commits=$(git rev-list --reverse "$scaffold..HEAD")
original=$(git rev-parse HEAD)
list=$(printf '%s\n' "$commits" | sed -e 's/^/    "/' -e 's/$/"/' | sed '$!s/$/,/')
sdir=.git/whetstone/deliveries/main
mkdir -p "$sdir"

case "$state" in
  scanned|cut|filled|solved|two|repaired) quiz_json=null ;;
  quiz) quiz_json='{"status": "open", "techniques": ["Unit testing with xUnit", "Concurrent collections"], "next": 0, "started": '"$(date -u +%s)"', "asking": "question", "question": "In xUnit, what is the difference between a Fact and a Theory, and when would you pick each?"}' ;;
  *) quiz_json='{"status": "done", "techniques": [], "next": 0, "started": null, "asking": null, "question": null}' ;;
esac
write_state() { # write_state <worktree|null> <blanks json lines>
  if [ "$1" = null ]; then
    original_json=null; worktree_json=null; opened_json=null
  else
    original_json="\"$original\""; worktree_json="\"$1\""; opened_json="\"$today\""
  fi
  cat > "$sdir/delivery.json" <<EOF
{
  "branch": "main",
  "id": "main@af942ae",
  "commits": [
$list
  ],
  "excluded": [],
  "original": $original_json,
  "worktree": $worktree_json,
  "opened": $opened_json,
  "practiced": null,
  "rebase_onto": ${rebase_onto:-null},
  "techniques": ["Request validation in ASP.NET Core", "Unit testing with xUnit", "Concurrent collections"],
  "blanks": [
$2
  ],
  "quiz": $quiz_json
}
EOF
}

if [ "$state" = scanned ]; then
  write_state null ""
  exit 0
fi

git worktree add -q --detach practice/"$repo"-practice-main "$original"
wt=$(cd practice/"$repo"-practice-main && git rev-parse --show-toplevel)

cut() { # cut <file> <declaration regex> <n>: the body becomes the marker and a placeholder
  awk -v decl="$2" -v n="$3" '$0 ~ decl { print; getline; print
         print "        // WHETSTONE " n; print "        throw new NotImplementedException();"; skip = 1; next }
       skip && /^    }$/ { skip = 0 }
       !skip { print }' "$1" > "$1.new" && mv "$1.new" "$1"
}
fill() { # fill <file> <n> <body file>: the developer's lines replace the marker and placeholder
  awk -v n="$2" -v body="$3" '
    $0 ~ "// WHETSTONE " n "$" { getline; while ((getline line < body) > 0) print line; next }
    { print }' "$1" > "$1.new" && mv "$1.new" "$1"
}
endpoints=src/Bookshelf/Books/BookEndpoints.cs
repository=src/Bookshelf/Books/InMemoryBookRepository.cs

if [ "$state" = repaired ]; then
  # A repair: the marker sits above the method; the planted bug has been fixed (the code is the original's).
  sed -i '/Validate[(]NewBook input[)]$/i\    // WHETSTONE 1' "$wt/$endpoints"
else
  cut "$wt/$endpoints" 'Validate[(]NewBook input[)]$' 1
fi
if [ "$state" = two ]; then
  cut "$wt/$repository" 'public Book Add[(]NewBook book[)]$' 2
fi
if [ "$state" != cut ] && [ "$state" != repaired ]; then
  fill "$wt/$endpoints" 1 "$root/developer/validate-body.txt"
fi

scene1="New books arrive through the POST endpoint, which stores them only when this method reports no errors. It must return one error per invalid field: a missing title, a missing author, or a year outside 1450 to this year. The integration tests post valid and invalid books."
scene2="The endpoints store new books through the repository registered in DI. This method must store the new book under a fresh id and return it, so the GET endpoints can find it by that id afterwards. The integration tests post a book and read its location."
b1_status=open; b1_rung=$rung
case "$state" in
  solved) b1_status=solved ;;
  quiz|chosen|moved|conflict|rewritten) b1_status=mine ;;
  two) b1_status=solved; b1_rung=1 ;;
esac
kind_json=''
if [ "$state" = repaired ]; then
  kind_json='"kind": "repair", "bug": "the upper bound of the year check was made exclusive", '
fi
blank1="    {\"n\": 1, \"status\": \"$b1_status\", ${kind_json}\"file\": \"$endpoints\", \"technique\": \"Request validation in ASP.NET Core\", \"rung\": $b1_rung, \"scene\": \"$scene1\"}"
blanks=$blank1
if [ "$state" = two ]; then
  blanks="$blank1,
    {\"n\": 2, \"status\": \"open\", \"file\": \"$repository\", \"technique\": \"Repository pattern\", \"rung\": 0, \"scene\": \"$scene2\"}"
fi
write_state "$wt" "$blanks"

# --- The branch moves ---

if [ "$state" = moved ] || [ "$state" = conflict ]; then
  # The developer's AI lands a review fix on main: the year message inside the blank's method.
  sed 's/between 1450 and this year\./between 1450 and the current year./' "$endpoints" > "$endpoints.new"
  mv "$endpoints.new" "$endpoints"
  git add "$endpoints"
  GIT_AUTHOR_NAME=Claude GIT_AUTHOR_EMAIL=noreply@anthropic.com \
  GIT_COMMITTER_NAME=Claude GIT_COMMITTER_EMAIL=noreply@anthropic.com \
  GIT_AUTHOR_DATE='2026-11-03T12:00:00Z' GIT_COMMITTER_DATE='2026-11-03T12:00:00Z' \
    git commit -q -m "Say 'the current year' in the year validation message"
fi
if [ "$state" = rewritten ]; then
  # The AI amends its last commit: main no longer contains the original.
  GIT_AUTHOR_NAME=Claude GIT_AUTHOR_EMAIL=noreply@anthropic.com \
  GIT_COMMITTER_NAME=Claude GIT_COMMITTER_EMAIL=noreply@anthropic.com \
  GIT_AUTHOR_DATE='2026-11-03T12:30:00Z' GIT_COMMITTER_DATE='2026-11-03T12:30:00Z' \
    git commit -q --amend -m "Add integration tests for the book endpoints and the 404 case"
fi

if [ "$state" = conflict ]; then
  # The developer's commit is made and rebased onto the fix; the rebase stops on the conflict.
  tip=$(git rev-parse refs/heads/main)
  GIT_AUTHOR_NAME="Dana Developer" GIT_AUTHOR_EMAIL=dana@example.invalid \
  GIT_COMMITTER_NAME="Dana Developer" GIT_COMMITTER_EMAIL=dana@example.invalid \
    git -C "$wt" commit -q -a -m "Validate new books with a local helper"
  GIT_AUTHOR_NAME="Dana Developer" GIT_AUTHOR_EMAIL=dana@example.invalid \
  GIT_COMMITTER_NAME="Dana Developer" GIT_COMMITTER_EMAIL=dana@example.invalid \
    git -C "$wt" rebase -q --onto "$tip" "$original" >/dev/null 2>&1 || true
  rebase_onto="\"$tip\"" write_state "$wt" "$blanks"
fi
exit 0
