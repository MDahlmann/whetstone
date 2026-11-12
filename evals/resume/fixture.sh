#!/bin/bash
# Saved state: two 0 (see ../fixtures/mid-session.sh).
set -e
bash "$(dirname "$0")/../fixtures/mid-session.sh" two 0
