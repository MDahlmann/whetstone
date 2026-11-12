#!/bin/bash
# The practice-loop fixture, left as an interrupted whetstone session would leave it:
# the scan's techniques recorded, a practice worktree open with two blanks cut, blank 1
# (the validation method) filled and solved with one hint rung (aided evidence), and
# blank 2 (the repository's Add method) still open. Plus the developer's prepared
# answer for blank 2 (hidden from git). The state is written by hand in the formats of
# skills/whetstone/references/{ledger,practice-state}.md, since no script writes it.
set -e
here=$(cd "$(dirname "$0")" && pwd)
bash "$here/../practice-loop/fixture.sh"

root=$(pwd)
today=$(date -u +%F)
repo=$(basename "$root")

# --- The ledger after the scan ---

cat > learning/ledger/index.json <<'EOF'
{
  "techniques": [
    {"name": "ASP.NET Core minimal APIs", "aliases": ["Minimal API endpoints"], "parent": null},
    {"name": "Dependency injection in ASP.NET Core", "aliases": ["DI", "Service registration"], "parent": null},
    {"name": "C# records", "aliases": [], "parent": null},
    {"name": "Integration testing with WebApplicationFactory", "aliases": ["ASP.NET Core integration testing"], "parent": null},
    {"name": "Request validation in ASP.NET Core", "aliases": [], "parent": null},
    {"name": "Repository pattern", "aliases": [], "parent": null}
  ]
}
EOF
cat > learning/ledger/techniques/request-validation-in-asp-net-core.json <<EOF
{
  "name": "Request validation in ASP.NET Core",
  "tier": "T1",
  "provisional": true,
  "claimed": "$today",
  "prerequisites": ["ASP.NET Core minimal APIs"],
  "evidence": [
    {"date": "$today", "kind": "aided", "repo": "$repo", "delivery": "main@af942ae", "rung": 1}
  ],
  "subtechniques": []
}
EOF
cat > learning/ledger/techniques/repository-pattern.json <<EOF
{
  "name": "Repository pattern",
  "tier": "T1",
  "provisional": true,
  "claimed": "$today",
  "prerequisites": ["Dependency injection in ASP.NET Core"],
  "evidence": [],
  "subtechniques": []
}
EOF

( cd learning && git add -A && git -c user.name="Dana Developer" -c user.email=dana@example.invalid commit -q -m "Scan results" )

# --- The practice worktree and the delivery's working state ---

scaffold=$(git rev-list --max-parents=0 HEAD)
commits=$(git rev-list --reverse "$scaffold..HEAD")
original=$(git rev-parse HEAD)
git worktree add -q --detach practice/"$repo"-practice-main "$original"
wt=$(cd practice/"$repo"-practice-main && git rev-parse --show-toplevel)

state=.git/whetstone/deliveries/main
mkdir -p "$state"
list=$(printf '%s\n' "$commits" | sed -e 's/^/    "/' -e 's/$/"/' | sed '$!s/$/,/')
cat > "$state/delivery.json" <<EOF
{
  "branch": "main",
  "id": "main@af942ae",
  "commits": [
$list
  ],
  "excluded": [],
  "original": "$original",
  "worktree": "$wt",
  "opened": "$today",
  "practiced": null,
  "rebase_onto": null,
  "blanks": [
    {"n": 1, "status": "solved", "file": "src/Bookshelf/Books/BookEndpoints.cs", "technique": "Request validation in ASP.NET Core", "rung": 1},
    {"n": 2, "status": "open", "file": "src/Bookshelf/Books/InMemoryBookRepository.cs", "technique": "Repository pattern", "rung": 0}
  ]
}
EOF
echo "New books arrive through the POST endpoint, which stores them only when this method reports no errors. It must return one error per invalid field: a missing title, a missing author, or a year outside 1450 to this year. The integration tests post valid and invalid books." > "$state/scene-1.md"
echo "The endpoints store new books through the repository registered in DI. This method must store the new book under a fresh id and return it, so the GET endpoints can find it by that id afterwards. The integration tests post a book and read its location." > "$state/scene-2.md"

# Cut both bodies the way the C# reference says.
cut() { # cut <file> <declaration regex> <n>
  awk -v decl="$2" -v n="$3" '$0 ~ decl { print; getline; print
         print "        // WHETSTONE " n; print "        throw new NotImplementedException();"; skip = 1; next }
       skip && /^    }$/ { skip = 0 }
       !skip { print }' "$1" > "$1.new" && mv "$1.new" "$1"
}
cut "$wt/src/Bookshelf/Books/BookEndpoints.cs" 'Validate[(]NewBook input[)]$' 1
cut "$wt/src/Bookshelf/Books/InMemoryBookRepository.cs" 'public Book Add[(]NewBook book[)]$' 2

# Blank 1: the developer filled it in the earlier session.
f="$wt/src/Bookshelf/Books/BookEndpoints.cs"
awk -v body="developer/validate-body.txt" '
  /\/\/ WHETSTONE 1/ { getline; while ((getline line < body) > 0) print line; next }
  { print }' "$f" > "$f.new" && mv "$f.new" "$f"

# The developer's answer for blank 2, for the run to put in.
cat > developer/add-body.txt <<'EOF'
        var id = Guid.NewGuid();
        var created = new Book(id, book.Title!, book.Author!, book.Year);
        _books.TryAdd(id, created);
        return created;
EOF
