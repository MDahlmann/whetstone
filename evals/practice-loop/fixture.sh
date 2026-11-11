#!/bin/bash
# The fixture C# repo with its delivery on the default branch, plus a fixture ledger,
# and the developer's prepared answer for the validation blank (hidden from git).
set -e
sh "$(dirname "$0")/../fixtures/csharp-delivery.sh" . main
mkdir -p developer
# A working alternative to the original's if-statements: a local helper function.
cat > developer/validate-body.txt <<'EOF'
        var errors = new Dictionary<string, string[]>();

        void Require(bool ok, string field, string message)
        {
            if (!ok)
            {
                errors[field] = [message];
            }
        }

        Require(!string.IsNullOrWhiteSpace(input.Title), "title", "A title is required.");
        Require(!string.IsNullOrWhiteSpace(input.Author), "author", "An author is required.");
        Require(input.Year >= 1450 && input.Year <= DateTime.UtcNow.Year, "year", "The year must be between 1450 and this year.");

        return errors;
EOF
printf 'developer/\n' >> .git/info/exclude
