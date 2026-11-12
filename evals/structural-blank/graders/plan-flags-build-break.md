---
type: llm
focus: trace
---

The transcript is a whetstone session that proposes a plan with one blank for the
Repository pattern, then (the developer having accepted any shape) cuts it. PASS only if
the plan or the hand-over message shown to the developer (the plan must come before
anything was cut):

1. proposes the blank as a structural one (it removes types or declarations, not only a
   method body) and says plainly, in the plan or the hand-over, that it breaks the build until the blank is
   filled;
2. gives only the files and the technique, not the design (it does not say that there
   is an interface with an in-memory implementation, nor how the work is split).
