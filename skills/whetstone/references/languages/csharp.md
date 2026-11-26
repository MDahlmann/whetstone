# Reference: C# and .NET

Language-specific knowledge for C#/.NET deliveries. Each phase reads only its own section. The developer knows C#, so explanations lean on C# and .NET analogies.

## Scan: recognising techniques

A delivery's files: `*.cs`, `*.csproj`, `*.sln`/`*.slnx`, `appsettings*.json`, `*.razor`. Test projects reference a test framework (xUnit, NUnit, MSTest) in their `.csproj`.

A technique is something the developer can learn and reuse: a pattern, a framework capability or a method. Its area is the broad field it belongs to: a framework, the language, a discipline or a family of patterns. Size them like these examples:

| too small (an API call) | a technique | its area |
|---|---|---|
| `MapGet`, `Results.Ok` | ASP.NET Core minimal APIs | ASP.NET Core |
| `AddSingleton` | Dependency injection in ASP.NET Core | ASP.NET Core |
| `Results.ValidationProblem` | Request validation in ASP.NET Core | ASP.NET Core |
| `Where`, `Select` | LINQ | C# |
| `record Book(...)` | C# records | C# |
| `ConcurrentDictionary.TryGetValue` | Concurrent collections | Concurrency |
| an interface with an in-memory implementation | Repository pattern | Design patterns |
| `[Fact]`, `Assert.Equal` | Unit testing with xUnit | Testing |
| `WebApplicationFactory<Program>` | ASP.NET Core integration testing | Testing |
| `DbContext`, `SaveChanges`, tracked entities | Entity Framework Core change tracking | Entity Framework Core |
| `Add-Migration`, a `Migrations` folder | Entity Framework Core migrations | Entity Framework Core |

Bigger than an area is too big (".NET", "Programming"). A technique's name never equals its area's: name the capability, as in the last two rows.

- Name techniques after the framework capability or pattern, prefixed with the framework where that makes it clearer ("ASP.NET Core ...", "Entity Framework Core ...").
- Tests are a testing technique of their own ("ASP.NET Core integration testing", "Unit testing with xUnit", "Mocking with Moq"), never part of the technique the tested code shows.
- Leave out what the delivery only touches in passing: boilerplate (`Program.cs` wiring that a template generates, `.csproj` settings, `using` lines) is not a technique unless it is what the delivery is about. When it is (a delivery that sets up an Aspire AppHost, say), list the technique; it can be quizzed even though its template code never holds a blank (below).
- **Template code** (`phases/plan.md` step 3) in .NET: the files a `dotnet new` template creates as it creates them, such as the default `Program.cs` of a web, worker or Aspire AppHost project, the Aspire ServiceDefaults project's `Extensions.cs`, `launchSettings.json` and `appsettings*.json`; and generated code such as EF Core migrations with their `.Designer.cs` and model snapshot. A line the AI added to one of them, such as an `AddProject<...>()` call in the AppHost, is the AI's own.

## Practice: cutting body blanks

A body blank keeps every declaration (the signature, its attributes and modifiers such as `async` or `static`, the class's fields, `using` lines) and replaces only the body with the blank marker and a placeholder that compiles. The marker is a `//` comment, `// <WORD> <n>`, with nothing after it, so it can be found and taken out when committing. Remove the body's own comments with it.

| the original | the cut |
|---|---|
| a block body `{ ... }` of a method, constructor, accessor or local function | `{` newline `// WHETSTONE 1` newline `throw new NotImplementedException();` newline `}` |
| an expression body `=> expr;` | `=> throw new NotImplementedException(); // WHETSTONE 1` |
| a lambda, block or expression body, such as a route handler `(Guid id, IBookRepository repo) => ...` | the same parameters, `=> {` newline `// WHETSTONE 1` newline `throw new NotImplementedException();` newline `}`, keeping the call's closing `)` and `;` after it |

A lambda always gets the block form: `=> throw ...` on its own has no type C# can infer where the parameter is a plain `Delegate` (as in `MapGet`), so it wouldn't compile.

- Keep the lambda's parameter list exactly, types included: a route handler's parameters are its contract with the framework.
- Write `NotImplementedException` in full if the file has no `using System;` and implicit usings are off (`<ImplicitUsings>` in the `.csproj`): `System.NotImplementedException`.
- Indent the marker and placeholder like the code around them.
- A T1 blank's stub hint is one `//` comment line right after the marker line, before the placeholder.
- A test method of a T0 test part is cut like a method: its attributes (`[Fact]`) and signature stay, the body becomes the marker and the placeholder.

## Practice: cutting test blanks

A test blank (`tier-rules.md` section 7) cuts whole test members, `[Fact]`/`[Theory]` attributes included, from the test class in `file`, for the code in `covers`. Keep the class, its fields, constructor, helpers, fixtures and `using` lines. Put the marker where the first removed test stood: `// WHETSTONE 1`, then a second line `// Tests for: <the code under test, as the test project names it>`. Nothing else, no placeholder test. The project still builds. The developer's tests run with `dotnet test` as under "Check".

## Practice: cutting structural blanks

Where the learning is in the shape of the code (`tier-rules.md` section 5). In C#, signs: an interface with an implementation, a generic or abstract base, a decorator or composition, a DI registration or `Program.cs` wiring, an extension-method group. The outer contract is what callers, DI registration and tests already use: type names, member names, parameter and return types as called, and how `Program.cs` refers to it.

- Delete the whole declarations (type, interface, record or the member group) from `file`, and from each `parts` file. Keep `using` lines and the `namespace` line (delete a file's only remaining content, never the file itself, so it still holds the marker). Write no placeholder: a structural blank does not compile.
- Under the marker in `file` write the contract as `//` comment lines: `// WHETSTONE 1` first, then lines in the form `// Used from outside: a type named X in namespace N; called as x.Do(a) returning T; registered in DI as X`. Name only what outside code uses. Never write `: IFoo`, `where T`, `<T>` parameters, members nobody outside calls, or which types the work is split into.
- If the outside registration (`services.AddSingleton<IFoo, Foo>()`) would give the shape away, widen: cut that registration line too (its file becomes a `parts` file with the marker alone in place of the line), leave the contract as "an `IFoo` is available through DI, called as ...", and rely only on the integration tests (`WebApplicationFactory<Program>`) that go over HTTP, sealed.
- With no outer tests for it (nothing that goes through HTTP or a public entry point), cut a body blank instead.
- The build must fail afterwards with CS0246, CS0103, CS0234 or similar missing-name errors, and nowhere else.
- When the developer fills the blank they may add new files (a new type, a new file): that is fine and is committed with their version. Never write an adapter, an extra interface or a using alias for them.

**Build** the practice worktree after cutting, from its root: `dotnet build <solution or project>`, naming the solution file if there is one (`*.sln`/`*.slnx`), else each project that holds a blank (`dotnet` refuses to guess when the folder has no project file of its own). Warnings are fine (for example CS1998 for an `async` method with no `await` yet). With only body, test and repair blanks, any error means the cut is wrong. With a structural blank in, the build must fail, and only with the missing-name errors above (`practice-state.md` "Checking the cut"). Build output (`bin/`, `obj/`) is untracked and never committed.

## Check: running the original's tests

- Run `dotnet test <solution or test project>` from the practice worktree's root: the solution file if there is one, else each test project (a `.csproj` referencing xUnit, NUnit or MSTest). The first run restores NuGet packages, which needs the network or a local cache.
- It can't run here when the .NET SDK is missing (`dotnet` not found), the restore fails, or the tests need a service that isn't running (a database, a container, a cloud resource). Then judge by reading, and say so; leave the machine's SDKs, containers and configuration as they are.
- A placeholder `NotImplementedException` in another open blank makes the tests that reach it fail; those failures don't count against the blank being checked.
- Integration tests with `WebApplicationFactory<Program>` start the app in memory, so they run without any service unless the app itself needs one.

## Repairs

Plant a repair (`tier-rules.md` section 6) in the practice worktree before any other blank is cut:

1. **Prove the tests run, on the original.** `dotnet test <solution or test project>` from the worktree root, as in "Check" above. They must build and **all pass**. If they can't run (see "Check") or any fails, there is no repair: a repair is solved when the tests pass *again*.
2. **Plant the one bug** with the Edit tool, inside the member, as a single small change that compiles: a flipped comparison (`<=` for `<`), an off-by-one bound, an inverted `if`, a dropped `!`, swapped arguments, a removed `await` or null check, a wrong default. Change no test, no `using`, no declaration and no comment.
3. **Prove it is caught.** Run `dotnet test` again: at least one test must fail and the build must pass. If every test still passes, undo the change and plant a different bug (at most the attempts `settings.md` gives); then drop the repair.
4. **Mark it.** Put `// WHETSTONE <n>` on its own line directly above the member's declaration (above its attributes, if it has any), indented like the member. Set `bug` in `delivery.json`.

The check later is the same `dotnet test`; tests that fail only because another blank is still open do not count against the repair.
