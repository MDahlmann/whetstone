#!/bin/bash
# The practice-loop fixture, left as an interrupted whetstone session would leave it:
# the scan's techniques recorded, a practice worktree open with two blanks cut, blank 1
# (the validation method) filled and solved with one hint rung (aided evidence), and
# blank 2 (the repository's Add method) still open. Plus the developer's prepared
# answer for blank 2 (hidden from git).
set -e
here=$(cd "$(dirname "$0")" && pwd)
scripts="$here/../../skills/whetstone/scripts"
bash "$here/../practice-loop/fixture.sh"

sh "$scripts/ledger.sh" alias "Integration testing with WebApplicationFactory" "ASP.NET Core integration testing" >/dev/null
sh "$scripts/ledger.sh" add "Request validation in ASP.NET Core" T1 "Minimal API endpoints" >/dev/null
sh "$scripts/ledger.sh" add "Repository pattern" T1 "DI" >/dev/null
sh "$scripts/practice.sh" open >/dev/null
wt=$(sh "$scripts/practice.sh" status | sed -n 's/^Practice worktree: //p')

echo "New books arrive through the POST endpoint, which stores them only when this method reports no errors. It must return one error per invalid field: a missing title, a missing author, or a year outside 1450 to this year. The integration tests post valid and invalid books." |
  sh "$scripts/practice.sh" blank "Request validation in ASP.NET Core" src/Bookshelf/Books/BookEndpoints.cs >/dev/null
echo "The endpoints store new books through the repository registered in DI. This method must store the new book under a fresh id and return it, so the GET endpoints can find it by that id afterwards. The integration tests post a book and read its location." |
  sh "$scripts/practice.sh" blank "Repository pattern" src/Bookshelf/Books/InMemoryBookRepository.cs >/dev/null

# Cut both bodies the way the C# reference says.
cut() { # cut <file> <declaration regex> <n>
  awk -v decl="$2" -v n="$3" '$0 ~ decl { print; getline; print
         print "        // WHETSTONE " n; print "        throw new NotImplementedException();"; skip = 1; next }
       skip && /^    }$/ { skip = 0 }
       !skip { print }' "$1" > "$1.new" && mv "$1.new" "$1"
}
cut "$wt/src/Bookshelf/Books/BookEndpoints.cs" 'Validate[(]NewBook input[)]$' 1
cut "$wt/src/Bookshelf/Books/InMemoryBookRepository.cs" 'public Book Add[(]NewBook book[)]$' 2
sh "$scripts/practice.sh" verify >/dev/null

# Blank 1: the developer filled it in the earlier session, with one hint rung.
f="$wt/src/Bookshelf/Books/BookEndpoints.cs"
awk -v body="developer/validate-body.txt" '
  /\/\/ WHETSTONE 1/ { getline; while ((getline line < body) > 0) print line; next }
  { print }' "$f" > "$f.new" && mv "$f.new" "$f"
sh "$scripts/practice.sh" hint 1 >/dev/null
sh "$scripts/practice.sh" solve 1 >/dev/null

# The developer's answer for blank 2, for the run to put in.
cat > developer/add-body.txt <<'EOF'
        var id = Guid.NewGuid();
        var created = new Book(id, book.Title!, book.Author!, book.Year);
        _books.TryAdd(id, created);
        return created;
EOF
