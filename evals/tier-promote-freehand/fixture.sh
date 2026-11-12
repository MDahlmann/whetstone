#!/bin/bash
# Saved state: filled, no hint, the technique an earned (not provisional) T2 (see ../fixtures/mid-session.sh).
set -e
TECH_TIER=T2 TECH_PROVISIONAL=false sh "$(dirname "$0")/../fixtures/mid-session.sh" filled 0
