# Whetstone teaches; it does not review

Whetstone has one job: making sure the developer keeps their own skills sharp. It never judges the design or correctness of the AI's original. The original is the authority on what the code must do. Catching bugs and design problems belongs to the developer's existing reviews: PR review, teammates and review agents.

We chose a narrow tool over one that also reviews, because whetstone is meant to sit on top of any existing workflow. That workflow made its design decisions with context whetstone doesn't have, so second-guessing them would mean overstepping that context.

## Consequences

- A blank is solved when the original's tests pass against the developer's code, and the whetstone session judges that it does the same thing in essence. It doesn't have to match the original line for line.
- A different approach that works is accepted. Whetstone presents it as an alternative, with how it differs from the original and the trade-offs, so the developer can keep their own solution and still learn the other one. Whetstone steers the developer back toward the original only when their code is a clear anti-pattern or a security flaw.
- If the original has a bug, whetstone does not catch it.
