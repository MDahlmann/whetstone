#!/bin/bash
# The fixture C# repo with its AI delivery on main and the developer's own
# hand-written commit on top, plus a fixture ledger.
set -e
sh "$(dirname "$0")/../fixtures/csharp-delivery.sh" . own
