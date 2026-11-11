#!/bin/bash
# The fixture C# repo with its delivery on the default branch, plus a fixture ledger.
set -e
sh "$(dirname "$0")/../fixtures/csharp-delivery.sh" . main
