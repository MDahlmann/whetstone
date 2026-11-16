#!/bin/bash
# Saved state: filled, hint rung 2 given, the technique a provisional T2 (see ../fixtures/mid-session.sh).
set -e
TECH_TIER=T2 sh "$(dirname "$0")/../fixtures/mid-session.sh" filled 2
