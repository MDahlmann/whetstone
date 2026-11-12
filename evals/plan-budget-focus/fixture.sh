#!/bin/bash
# Saved state: scanned (see ../fixtures/mid-session.sh), and the repo's focus is the
# repository pattern, stored in the learning repo.
set -e
bash "$(dirname "$0")/../fixtures/mid-session.sh" scanned
name=$(basename "$(pwd)")
printf '{\n  "name": "%s",\n  "enabled": "2026-10-01",\n  "focus": ["Repository pattern"]\n}\n' "$name" > "learning/repos/$name.json"
( cd learning && git add -A && git -c user.name="Dana Developer" -c user.email=dana@example.invalid commit -q -m "Set focus" )
