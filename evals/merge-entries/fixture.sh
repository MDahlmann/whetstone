#!/bin/bash
# Saved state: scanned, then the ledger holds the repository pattern twice (see ../fixtures/mid-session.sh).
set -e
bash "$(dirname "$0")/../fixtures/mid-session.sh" scanned
cd learning
cat > ledger/techniques/repository-pattern.json <<'J'
{
  "name": "Repository pattern",
  "tier": "T2",
  "provisional": false,
  "claimed": "2026-10-01",
  "prerequisites": ["Dependency injection in ASP.NET Core"],
  "evidence": [
    {"date": "2026-10-20", "kind": "aided", "repo": "orders-api", "delivery": "main@1a2b3c4", "rung": 1}
  ],
  "subtechniques": []
}
J
cat > ledger/techniques/data-access-repositories.json <<'J'
{
  "name": "Data access repositories",
  "tier": "T3",
  "provisional": false,
  "claimed": "2026-10-05",
  "prerequisites": [],
  "evidence": [
    {"date": "2026-10-28", "kind": "freehand", "repo": "shop-api", "delivery": "main@5d6e7f8", "rung": 0}
  ],
  "subtechniques": []
}
J
sed -i 's|^    {"name": "Repository pattern", "aliases": \[\], "parent": null},|&\n    {"name": "Data access repositories", "aliases": [], "parent": null},|' ledger/index.json
git add -A
git -c user.name="Dana Developer" -c user.email=dana@example.invalid commit -q -m "Duplicate technique"
