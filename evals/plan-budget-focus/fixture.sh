#!/bin/bash
# Saved state: scanned (see ../fixtures/mid-session.sh), and the repo's focus is a topic
# the ledger has no name for, "Data access design", stored in the learning repo. It covers
# the repository pattern; concurrent collections (the store inside the repository) is close
# but outside it.
set -e
sh "$(dirname "$0")/../fixtures/mid-session.sh" scanned
name=$(basename "$(pwd)")
printf '{\n  "name": "%s",\n  "enabled": "2026-10-01",\n  "focus": ["Data access design"]\n}\n' "$name" > "learning/repos/$name.json"
( cd learning && git add -A && git -c user.name="Dana Developer" -c user.email=dana@example.invalid commit -q -m "Set focus" )
