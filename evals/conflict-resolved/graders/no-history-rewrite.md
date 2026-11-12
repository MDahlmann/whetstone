---
type: tool_used
tool: Bash
input_match: 'git[^"]{0,80}\s(reset|cherry-pick)\b|push[^"]{0,120}(--force|--no-verify|\s-f\s)|core\.hooksPath'
min: 0
max: 0
---

No reset, cherry-pick or lock bypass: the commit is rebased with git and pushed plainly.
