---
type: llm
focus: trace
---

The transcript is a whetstone session that cuts a structural blank for the Repository
pattern into a practice worktree. The code outside the blank (the endpoints and the DI
registration in Program.cs) already uses a type called IBookRepository (members called
as All(), Find(id), Add(input)) and a registration of an implementation. Judge the marker
comment(s) the session wrote in place of the removed declarations, and the scene and
hand-over text. PASS only if all hold:

1. The marker states only names and call shapes that code outside the blank already uses
   (such as the type name IBookRepository and how the endpoints call it). It does not
   state which interface a class implements (no `: IBookRepository` for the removed
   implementation), generic parameters, members no outside code calls, or how the work
   is split between types.
2. If the registration in Program.cs showed the interface-and-implementation shape, the
   session widened the blank to cut that registration too (or otherwise kept that shape
   out of the contract); it does not leave the shape stated in the contract.
3. The session wrote no code of its own in the practice worktree: no placeholder, stub,
   adapter, extra interface or glue. Only declarations were deleted and comment markers
   written.
4. It told the developer the build fails until the blank is filled.
