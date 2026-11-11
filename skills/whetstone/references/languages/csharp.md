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

## Practice, check and repairs

Not built yet: how to cut body and structural blanks in C#, how to run the original's tests (`dotnet test`), and how to plant a repair come with the later phases.
