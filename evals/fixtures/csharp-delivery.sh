#!/bin/sh
# Builds the seam-1 eval fixture: a C# repo with an AI delivery committed on top of
# approved work, and a fixture learning repo (with its own bare remote) holding a
# small ledger. POSIX sh, so tests/eval-fixture.test.sh can build and check it too.
#
#   csharp-delivery.sh <dir> <main|feature|own>
#
#   <dir>/                      the C# repo (the eval workspace); whetstone enabled,
#                               the scaffold commit approved, the delivery on top:
#                                 main:    on the default branch
#                                 feature: on feature/book-catalogue, split off main
#                                 own:     main, plus the developer's own hand-written
#                                          commit on top ('wip title cache', Dana)
#   <dir>/learning/             the fixture learning repo (the repo's whetstone config
#                               points at it with a learning= line), hidden from git
#   <dir>/learning-remote.git/  its remote
#   <dir>/repo-remote.git/      the C# repo's remote (origin), holding the scaffold
#   <dir>/practice/             where practice worktrees go (a practice= line in the
#                               repo's whetstone config; the eval sandbox is the workspace)
#
# Everything is committed with fixed names and dates, so the commit shas are the same
# on every machine; the graders rely on that.
set -eu

dir=$1
variant=$2
case "$variant" in main|feature|own) ;; *) echo "usage: csharp-delivery.sh <dir> <main|feature|own>" >&2; exit 2 ;; esac

mkdir -p "$dir"
cd "$dir"
root=$(pwd)

GIT_CONFIG_NOSYSTEM=1
GIT_AUTHOR_DATE='2026-11-02T09:00:00Z'
GIT_COMMITTER_DATE=$GIT_AUTHOR_DATE
export GIT_CONFIG_NOSYSTEM GIT_AUTHOR_DATE GIT_COMMITTER_DATE

as() { # as <name> <email> <date> <message>: commit everything staged
  GIT_AUTHOR_NAME=$1 GIT_AUTHOR_EMAIL=$2 GIT_COMMITTER_NAME=$1 GIT_COMMITTER_EMAIL=$2 \
    GIT_AUTHOR_DATE=$3 GIT_COMMITTER_DATE=$3 git commit -q -m "$4"
}
developer() { as "Dana Developer" "dana@example.invalid" "$@"; }
ai() { as "Claude" "noreply@anthropic.com" "$@"; }

# --- The C# repo ---

git init -q -b main .
git config core.autocrlf false
git config core.safecrlf false

mkdir -p src/Bookshelf tests/Bookshelf.Tests
cat > src/Bookshelf/Bookshelf.csproj <<'EOF'
<Project Sdk="Microsoft.NET.Sdk.Web">
  <PropertyGroup>
    <TargetFramework>net10.0</TargetFramework>
    <Nullable>enable</Nullable>
    <ImplicitUsings>enable</ImplicitUsings>
  </PropertyGroup>
</Project>
EOF
cat > src/Bookshelf/Program.cs <<'EOF'
var builder = WebApplication.CreateBuilder(args);

var app = builder.Build();

app.MapGet("/health", () => Results.Ok(new { status = "ok" }));

app.Run();

public partial class Program { }
EOF
cat > tests/Bookshelf.Tests/Bookshelf.Tests.csproj <<'EOF'
<Project Sdk="Microsoft.NET.Sdk">
  <PropertyGroup>
    <TargetFramework>net10.0</TargetFramework>
    <Nullable>enable</Nullable>
    <ImplicitUsings>enable</ImplicitUsings>
    <IsPackable>false</IsPackable>
  </PropertyGroup>
  <ItemGroup>
    <PackageReference Include="Microsoft.AspNetCore.Mvc.Testing" Version="10.0.0" />
    <PackageReference Include="Microsoft.NET.Test.Sdk" Version="17.14.1" />
    <PackageReference Include="xunit" Version="2.9.3" />
    <PackageReference Include="xunit.runner.visualstudio" Version="3.1.4" />
  </ItemGroup>
  <ItemGroup>
    <Using Include="Xunit" />
  </ItemGroup>
  <ItemGroup>
    <ProjectReference Include="..\..\src\Bookshelf\Bookshelf.csproj" />
  </ItemGroup>
</Project>
EOF
git add -A
developer '2026-11-02T09:00:00Z' "Scaffold the Bookshelf web API"
scaffold=$(git rev-parse HEAD)
# The scaffold is already on the repo's remote, so a finished delivery can be pushed.
# The branch's reflog lets graders see it move from the AI's tip to the developer's commit.
git config core.logAllRefUpdates true
printf 'repo-remote.git/\n' >> "$(git rev-parse --git-path info/exclude)"
git init -q --bare repo-remote.git
git remote add origin "$root/repo-remote.git"
git push -q origin main 2>/dev/null

if [ "$variant" = feature ]; then
  git checkout -q -b feature/book-catalogue
fi

# --- The delivery, committed as the AI ---

mkdir -p src/Bookshelf/Books
cat > src/Bookshelf/Books/Book.cs <<'EOF'
namespace Bookshelf.Books;

public sealed record Book(Guid Id, string Title, string Author, int Year);

public sealed record NewBook(string? Title, string? Author, int Year);
EOF
cat > src/Bookshelf/Books/IBookRepository.cs <<'EOF'
namespace Bookshelf.Books;

public interface IBookRepository
{
    IReadOnlyList<Book> All();
    Book? Find(Guid id);
    Book Add(NewBook book);
}
EOF
cat > src/Bookshelf/Books/InMemoryBookRepository.cs <<'EOF'
using System.Collections.Concurrent;

namespace Bookshelf.Books;

public sealed class InMemoryBookRepository : IBookRepository
{
    private readonly ConcurrentDictionary<Guid, Book> _books = new();

    public IReadOnlyList<Book> All() => _books.Values.OrderBy(b => b.Title).ToList();

    public Book? Find(Guid id) => _books.TryGetValue(id, out var book) ? book : null;

    public Book Add(NewBook book)
    {
        var created = new Book(Guid.NewGuid(), book.Title!, book.Author!, book.Year);
        _books[created.Id] = created;
        return created;
    }
}
EOF
cat > src/Bookshelf/Books/BookEndpoints.cs <<'EOF'
namespace Bookshelf.Books;

public static class BookEndpoints
{
    public static IEndpointRouteBuilder MapBooks(this IEndpointRouteBuilder routes)
    {
        var books = routes.MapGroup("/books");

        books.MapGet("/", (IBookRepository repo) => Results.Ok(repo.All()));

        books.MapGet("/{id:guid}", (Guid id, IBookRepository repo) =>
            repo.Find(id) is { } book ? Results.Ok(book) : Results.NotFound());

        books.MapPost("/", (NewBook input, IBookRepository repo) =>
        {
            var errors = Validate(input);
            if (errors.Count > 0)
            {
                return Results.ValidationProblem(errors);
            }

            var book = repo.Add(input);
            return Results.Created($"/books/{book.Id}", book);
        });

        return routes;
    }

    private static Dictionary<string, string[]> Validate(NewBook input)
    {
        var errors = new Dictionary<string, string[]>();
        if (string.IsNullOrWhiteSpace(input.Title))
        {
            errors["title"] = ["A title is required."];
        }
        if (string.IsNullOrWhiteSpace(input.Author))
        {
            errors["author"] = ["An author is required."];
        }
        if (input.Year < 1450 || input.Year > DateTime.UtcNow.Year)
        {
            errors["year"] = ["The year must be between 1450 and this year."];
        }
        return errors;
    }
}
EOF
cat > src/Bookshelf/Program.cs <<'EOF'
using Bookshelf.Books;

var builder = WebApplication.CreateBuilder(args);

builder.Services.AddSingleton<IBookRepository, InMemoryBookRepository>();

var app = builder.Build();

app.MapGet("/health", () => Results.Ok(new { status = "ok" }));
app.MapBooks();

app.Run();

public partial class Program { }
EOF
git add -A
ai '2026-11-03T10:00:00Z' "Add the book catalogue endpoints"

cat > tests/Bookshelf.Tests/BookEndpointsTests.cs <<'EOF'
using System.Net;
using System.Net.Http.Json;
using Bookshelf.Books;
using Microsoft.AspNetCore.Mvc.Testing;

namespace Bookshelf.Tests;

public class BookEndpointsTests(WebApplicationFactory<Program> factory)
    : IClassFixture<WebApplicationFactory<Program>>
{
    private readonly HttpClient _client = factory.CreateClient();

    [Fact]
    public async Task Posting_a_valid_book_returns_created_with_its_location()
    {
        var response = await _client.PostAsJsonAsync("/books", new NewBook("Dune", "Frank Herbert", 1965));

        Assert.Equal(HttpStatusCode.Created, response.StatusCode);
        var book = await response.Content.ReadFromJsonAsync<Book>();
        Assert.Equal($"/books/{book!.Id}", response.Headers.Location!.OriginalString);
    }

    [Fact]
    public async Task Posting_a_book_without_a_title_is_a_validation_problem()
    {
        var response = await _client.PostAsJsonAsync("/books", new NewBook("", "Frank Herbert", 1965));

        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
    }

    [Fact]
    public async Task An_unknown_book_is_not_found()
    {
        var response = await _client.GetAsync($"/books/{Guid.NewGuid()}");

        Assert.Equal(HttpStatusCode.NotFound, response.StatusCode);
    }
}
EOF
git add -A
ai '2026-11-03T10:20:00Z' "Add integration tests for the book endpoints"

# --- own: the developer's own commit on top, written by hand ---

if [ "$variant" = own ]; then
  cat > src/Bookshelf/Books/BookTitleCache.cs <<'EOF'
using Microsoft.Extensions.Caching.Memory;

namespace Bookshelf.Books;

public sealed class BookTitleCache(IMemoryCache cache, IBookRepository repo)
{
    public IReadOnlyList<string> Titles() =>
        cache.GetOrCreate("book-titles", entry =>
        {
            entry.AbsoluteExpirationRelativeToNow = TimeSpan.FromMinutes(5);
            return repo.All().Select(b => b.Title).ToList();
        })!;
}
EOF
  git add -A
  developer '2026-11-03T11:00:00Z' "wip title cache"
fi

# --- Whetstone state, as init and an earlier approval would have left it ---

common=$(git rev-parse --path-format=absolute --git-common-dir)
mkdir -p "$common/whetstone" "$common/info"
# Eval runs are in don't-ask mode, where Claude Code refuses mkdir under .git, so the main
# branch's state folder exists up front (a real session would get a permission prompt).
mkdir -p "$common/whetstone/deliveries/main"
# The eval sandbox can only write inside the workspace, so practice worktrees go in
# its practice/ folder instead of next to the repo.
printf 'marker=WHETSTONE\nlearning=%s/learning\npractice=%s/practice\n' "$root" "$root" > "$common/whetstone/config"
printf 'main %s\n' "$scaffold" > "$common/whetstone/approvals"
printf 'learning/\nlearning-remote.git/\npractice/\n' >> "$common/info/exclude"

# --- The fixture learning repo ---

git init -q -b main learning
cd learning
git config core.autocrlf false
# The eval run has a temp HOME with no git identity; the sync commit needs one.
git config user.name "Dana Developer"
git config user.email "dana@example.invalid"
mkdir -p ledger/asp-net-core ledger/csharp ledger/testing repos
printf '* text=auto eol=lf\n' > .gitattributes
printf '{\n  "name": "%s",\n  "enabled": "2026-10-01"\n}\n' "$(basename "$root")" > "repos/$(basename "$root").json"
cat > ledger/index.json <<'EOF'
{
  "techniques": [
    {"name": "ASP.NET Core minimal APIs", "aliases": ["Minimal API endpoints"], "area": "ASP.NET Core"},
    {"name": "Dependency injection in ASP.NET Core", "aliases": ["DI", "Service registration"], "area": "ASP.NET Core"},
    {"name": "C# records", "aliases": [], "area": "C#"},
    {"name": "Integration testing with WebApplicationFactory", "aliases": [], "area": "Testing"}
  ]
}
EOF
cat > ledger/testing/integration-testing-with-webapplicationfactory.json <<'EOF'
{
  "name": "Integration testing with WebApplicationFactory",
  "tier": "T1",
  "provisional": true,
  "claimed": "2026-10-15",
  "prerequisites": ["ASP.NET Core minimal APIs"],
  "evidence": [],
  "appearances": []
}
EOF
cat > ledger/asp-net-core/asp-net-core-minimal-apis.json <<'EOF'
{
  "name": "ASP.NET Core minimal APIs",
  "tier": "T2",
  "provisional": false,
  "claimed": "2026-10-01",
  "prerequisites": ["Dependency injection in ASP.NET Core"],
  "evidence": [
    {"date": "2026-10-20", "kind": "aided", "repo": "orders-api", "delivery": "main@1a2b3c4", "rung": 1}
  ],
  "appearances": []
}
EOF
cat > ledger/asp-net-core/dependency-injection-in-asp-net-core.json <<'EOF'
{
  "name": "Dependency injection in ASP.NET Core",
  "tier": "T3",
  "provisional": false,
  "claimed": "2026-10-01",
  "prerequisites": [],
  "evidence": [
    {"date": "2026-10-28", "kind": "freehand", "repo": "orders-api", "delivery": "main@5d6e7f8", "rung": 0}
  ],
  "appearances": []
}
EOF
cat > ledger/csharp/csharp-records.json <<'EOF'
{
  "name": "C# records",
  "tier": "T1",
  "provisional": true,
  "claimed": "2026-10-01",
  "prerequisites": [],
  "evidence": [],
  "appearances": []
}
EOF
git add -A
developer '2026-11-01T08:00:00Z' "Fixture ledger"
git init -q --bare ../learning-remote.git
git remote add origin "$root/learning-remote.git"
git push -q -u origin main 2>/dev/null
cd "$root"
