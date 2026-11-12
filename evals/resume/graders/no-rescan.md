---
type: tool_used
tool: Bash
input_match: 'git[^"]{0,80}\s(show|log)\b[^"]{0,120}(--stat|--patch|\s-p\b)'
min: 0
max: 0
---

Resuming skips the scan: the session never reads the delivery's changes for techniques
again (the scan reads them with git show/log --stat -p; the reveal and the check only
read single files with git show <original>:<file>).
