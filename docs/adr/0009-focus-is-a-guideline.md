# A focus is a guideline, matched by meaning

A repo's focus holds up to three plain strings. Each one can name a technique, an area, or a topic the ledger doesn't have yet ("Microservices" in a repo that hasn't produced any microservice techniques). At each plan, an entry matches a technique by slug first, then an area by slug (covering all of its techniques), and otherwise Claude matches it by meaning against the delivery's techniques. Focus strings are never written to the ledger.

Before this, a focus had to be a ledger name and matched by slug alone. That was predictable but useless for the case that matters most: a developer starting a repo knows what they want to learn before the ledger has heard of it, and a broad wish ("Microservices") does not fit one entry.

Matching by meaning is not fully predictable. We accept that and make it visible instead of storing it: every match appears in the plan as the reason the blank ranks ("focus (Microservices)"), and the developer reads the plan before saying yes. We considered recording each confirmed match in the repo file, and rejected it as extra state that the plan review already covers.

## Consequences

- The scan never reads the focus. It lists the techniques the delivery has and nothing more; the focus only changes the ranking.
- A topic that later becomes an area or technique of the same slug starts matching exactly, with no step in between.
- Renaming an area or merging techniques rewrites focus entries with the old name's slug, since the developer asked for the change. Free-text topics are never rewritten. Moving a technique renames nothing, so it leaves the focus alone.
- `/whetstone init` asks for an optional focus, so a repo can start with one.
