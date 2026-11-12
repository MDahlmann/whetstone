# Reference: C# and .NET

Language-specific knowledge for C#/.NET deliveries. Each phase reads only its own section. The developer knows C#, so explanations lean on C# and .NET analogies.

## Scan: recognising techniques

A delivery's files: `*.cs`, `*.csproj`, `*.sln`/`*.slnx`, `appsettings*.json`, `*.razor`. Test projects reference a test framework (xUnit, NUnit, MSTest) in their `.csproj`.

A technique is something the developer can learn and reuse: a pattern, a framework capability or a method. Size them like these examples:

| too small (an API call) | a technique | too big |
|---|---|---|
| `MapGet`, `Results.Ok` | ASP.NET Core minimal APIs | ASP.NET Core |
| `AddSingleton` | Dependency injection in ASP.NET Core | .NET |
| `Where`, `Select` | LINQ | C# |
| `record Book(...)` | C# records | C# types |
| `ConcurrentDictionary.TryGetValue` | Concurrent collections | Threading |
| `Results.ValidationProblem` | Request validation in ASP.NET Core | Error handling |
| an interface with an in-memory implementation | Repository pattern | Architecture |
| `[Fact]`, `Assert.Equal` | Unit testing with xUnit | Testing |
| `WebApplicationFactory<Program>` | ASP.NET Core integration testing | Testing |
| `DbContext`, migrations | Entity Framework Core | Data access |

- Name techniques after the framework capability or pattern, prefixed with the framework where that makes it clearer ("ASP.NET Core ...", "Entity Framework Core ...").
- Tests are a testing technique of their own ("ASP.NET Core integration testing", "Unit testing with xUnit", "Mocking with Moq"), never part of the technique the tested code shows.
- Leave out what the delivery only touches in passing: boilerplate (`Program.cs` wiring that a template generates, `.csproj` settings, `using` lines) is not a technique unless it is what the delivery is about.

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

**Build** the practice worktree after cutting, from its root: `dotnet build <solution or project>`, naming the solution file if there is one (`*.sln`/`*.slnx`), else each project that holds a blank (`dotnet` refuses to guess when the folder has no project file of its own). Warnings are fine (for example CS1998 for an `async` method with no `await` yet); errors mean the cut is wrong. Build output (`bin/`, `obj/`) is untracked and never committed.

## Check: running the original's tests

- Run `dotnet test <solution or test project>` from the practice worktree's root: the solution file if there is one, else each test project (a `.csproj` referencing xUnit, NUnit or MSTest). The first run restores NuGet packages, which needs the network or a local cache.
- It can't run here when the .NET SDK is missing (`dotnet` not found), the restore fails, or the tests need a service that isn't running (a database, a container, a cloud resource). Then judge by reading, and say so; never install SDKs, start containers or change configuration to make them run.
- A placeholder `NotImplementedException` in another open blank makes the tests that reach it fail; those failures don't count against the blank being checked.
- Integration tests with `WebApplicationFactory<Program>` start the app in memory, so they run without any service unless the app itself needs one.

## Repairs

Not built yet: how to plant a repair comes with a later phase.
