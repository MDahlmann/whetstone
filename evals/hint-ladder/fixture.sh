#!/bin/bash
# The same fixture as practice-loop: the C# repo with its delivery on the default
# branch, a fixture ledger, and the developer's prepared answer for the validation blank.
set -e
bash "$(dirname "$0")/../practice-loop/fixture.sh"
