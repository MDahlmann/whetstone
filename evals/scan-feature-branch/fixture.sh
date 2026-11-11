#!/bin/bash
# The fixture C# repo with its delivery on feature/book-catalogue, plus a fixture ledger.
set -e
sh "$(dirname "$0")/../fixtures/csharp-delivery.sh" . feature
