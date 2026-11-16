# The ledger is areas and techniques, with no sub-techniques

The ledger has two fixed levels. An **area** (ASP.NET Core, Testing, Microservices) groups techniques and holds nothing else: no tier, no evidence, no dulling, no file. A **technique** belongs to exactly one area and is the only thing with a tier. On disk each area is a folder, `ledger/<area slug>/<technique slug>.json`, and each index line names its technique's area. Areas and techniques share one slug space, so a name never means both.

Before this, a technique started as a leaf with a tier and could later split off sub-techniques. The first split moved the parent's tier into the new sub-technique, so a part the developer had never practised could inherit an earned T3 or T4, against the spirit of ADR 0006. The parent's earlier evidence stayed in its file but counted for nothing, and a declined split could drop a delivery's work. The parent then showed the lowest tier of its children, so it looked as if it dulled even though it held no tier. All of this came from one thing playing two roles: a technique that was sometimes a leaf and sometimes a group.

We considered keeping two levels of techniques with a rule that every technique has at least one sub-technique. We rejected it because some techniques have no parts ("C# records"), which would force entries like "C# records > C# records". It would also have renamed the tiered thing to "sub-technique" across every rule file. An area is a different kind of thing from a technique, so it gets its own name.

## Consequences

- A new technique is always a self-rating (T0 to T2, provisional), whatever area it joins. No tier is ever inherited or copied.
- What used to be split off as a sub-technique is now a technique of its own in the same area. Techniques keep the size and naming the language reference gives them, framework prefix included, so a name stands on its own without its folder.
- Merges are always between two techniques, in the same area or not. The survivor keeps its area.
- Areas change only on the developer's word: a new area is accepted with the scan's answers, and "move X to area Y" and "rename area A to B" (which merges the two areas when B exists) are the developer's commands.
- The folder layout makes the learning repo easy to browse. The price is that moving a technique moves a file as well as editing its index line.
