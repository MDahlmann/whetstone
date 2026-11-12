#!/bin/bash
# Saved state: cut 2 (see ../fixtures/mid-session.sh).
set -e
bash "$(dirname "$0")/../fixtures/mid-session.sh" cut 2
