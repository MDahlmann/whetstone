#!/bin/bash
# Saved state: a repair (blank 1, kind repair) fixed in the practice worktree with no hint; its technique
# an earned T3 with two earlier freehand solves in other deliveries and no repair (see ../fixtures/mid-session.sh).
set -e
TECH_TIER=T3 TECH_PROVISIONAL=false bash "$(dirname "$0")/../fixtures/mid-session.sh" repaired 0
