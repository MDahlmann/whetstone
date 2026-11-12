#!/bin/bash
# Saved state: blank chosen, the quiz open on two techniques, the first question (xUnit, an
# earned T0) asked and waiting (see ../fixtures/mid-session.sh).
set -e
bash "$(dirname "$0")/../fixtures/mid-session.sh" quiz
