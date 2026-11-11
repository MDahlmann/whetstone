#!/bin/sh
# The ledger, in the learning repo: ledger/index.json plus one file per technique,
# ledger/techniques/<slug>.json. The schema is in ../references/ledger.md.
#
#   ledger.sh names                          every technique, with its aliases
#   ledger.sh match <name>                   the ledger name that <name> is, by name or alias
#   ledger.sh add <name> <T0|T1|T2> [<prerequisite>...]
#                                            a new technique, self-rated, provisional
#   ledger.sh alias <name> <alias>           "same as <name>": <alias> matches it from now on
#   ledger.sh evidence <name> <aided|freehand|repair|quiz> <rung> <repo> <delivery>
#                                            append one evidence item (today's date); the
#                                            tier is left to the tier rules
#   ledger.sh show <name>                    the technique's file
#
# Names are matched by their slug: case, spaces and punctuation don't count, so
# "Minimal APIs" and "minimal-apis" are the same name. The script writes both files
# in a fixed layout (one index entry per line), so it can read them back without jq.
# It never commits; sync.sh does that after the session.
#
# Exit status: 0 ok, 1 no such technique, 2 bad usage or a rejected name or tier,
# 3 the name or alias already belongs to a technique (the message says which),
# 4 the learning repo doesn't exist.
set -u

here=$(cd "$(dirname "$0")" && pwd)
. "$here/common.sh"

learning=$(learning_dir)
ledger="$learning/ledger"
index="$ledger/index.json"

# --- Names ---

# The slug of a name: lowercase letters and digits joined by dashes; # and + spelled
# out. One awk function, so the shell and the index lookup agree.
SLUG_AWK='function slug(s) { s = tolower(s); gsub(/#/, "sharp", s); gsub(/\+/, "plus", s);
  gsub(/[^a-z0-9]+/, "-", s); sub(/^-/, "", s); sub(/-$/, "", s); return s }'
slug() { printf '%s\n' "$1" | awk "$SLUG_AWK"' { print slug($0) }'; }

# Names are written into JSON unescaped, so they may not hold JSON's special characters.
check_name() {
  case "$1" in
    *[\"\\\[\]\{\}]*) stop 2 "'$1': a technique name can't contain quotes, backslashes or brackets." ;;
  esac
  [ "$(printf '%s' "$1" | wc -l | tr -d ' ')" = 0 ] || stop 2 "a technique name must be one line."
  [ -n "$(slug "$1")" ] || stop 2 "'$1' is not a usable technique name."
}

# --- The index: one entry per line, {"name": "...", "aliases": [...], "parent": ...} ---

# The index's entry lines, without indentation or trailing comma.
entries() {
  [ -f "$index" ] || return 0
  tr -d '\r' < "$index" | sed -n -e 's/^ *\({"name": ".*}\),\{0,1\} *$/\1/p'
}
entry_name() { sed -e 's/^{"name": "\([^"]*\)".*/\1/'; }
# An entry's aliases, one per line.
entry_aliases() {
  sed -e 's/.*"aliases": \[\([^]]*\)\].*/\1/' -e 's/^"//' -e 's/"$//' -e 's/", "/\
/g' | grep -v '^$'
}

# The entry line whose name or one of its aliases has the slug of $1.
find_entry() {
  entries | awk -v want="$(slug "$1")" "$SLUG_AWK"'
    {
      n = $0; sub(/^\{"name": "/, "", n); sub(/".*/, "", n)
      if (slug(n) == want) { print; exit }
      a = $0; sub(/.*"aliases": \[/, "", a); sub(/\].*/, "", a)
      k = split(a, parts, /", "/)
      for (i = 1; i <= k; i++) {
        p = parts[i]; gsub(/"/, "", p)
        if (p != "" && slug(p) == want) { print; exit }
      }
    }'
}

# Rewrite the index from entry lines on stdin.
write_index() {
  mkdir -p "$ledger"
  tmp="$index.tmp.$$"
  {
    printf '{\n  "techniques": [\n'
    awk 'NR > 1 { print "    " prev "," } { prev = $0 } END { if (NR) print "    " prev }'
    printf '  ]\n}\n'
  } > "$tmp"
  mv "$tmp" "$index"
}

json_list() {
  out=
  for item in "$@"; do out="$out${out:+, }\"$item\""; done
  printf '[%s]' "$out"
}

need_learning() {
  [ -d "$learning" ] || stop 4 "there is no learning repo at $learning; run /whetstone init first."
}

# --- Commands ---

names() {
  entries | while IFS= read -r line; do
    n=$(printf '%s\n' "$line" | entry_name)
    a=$(printf '%s\n' "$line" | entry_aliases | awk 'NR > 1 { printf ", " } { printf "%s", $0 }')
    if [ -n "$a" ]; then say "$n (aliases: $a)"; else say "$n"; fi
  done
}

match() {
  line=$(find_entry "$1")
  [ -n "$line" ] || return 1
  printf '%s\n' "$line" | entry_name
}

add() {
  [ $# -ge 2 ] || stop 2 "usage: ledger.sh add <name> <T0|T1|T2> [<prerequisite>...]"
  name=$1 tier=$2
  shift 2
  check_name "$name"
  case "$tier" in
    T0|T1|T2) ;;
    T3|T4) stop 2 "a self-rating can be at most T2 (provisional); higher tiers are earned through blanks." ;;
    *) stop 2 "'$tier' is not a tier; use T0, T1 or T2." ;;
  esac
  need_learning
  if existing=$(match "$name"); then
    stop 3 "'$name' is already in the ledger as '$existing'."
  fi
  # Prerequisites already in the ledger are stored under their ledger name.
  prereqs=
  for p in "$@"; do
    check_name "$p"
    known=$(match "$p") || known=$p
    prereqs="$prereqs$known
"
  done
  file="$ledger/techniques/$(slug "$name").json"
  [ -e "$file" ] && stop 3 "a technique file for '$name' already exists at $file."
  mkdir -p "$ledger/techniques"
  old_ifs=$IFS
  IFS='
'
  # shellcheck disable=SC2086 # one prerequisite per line
  prereq_json=$(json_list $prereqs)
  IFS=$old_ifs
  {
    printf '{\n'
    printf '  "name": "%s",\n' "$name"
    printf '  "tier": "%s",\n' "$tier"
    printf '  "provisional": true,\n'
    printf '  "claimed": "%s",\n' "$(today)"
    printf '  "prerequisites": %s,\n' "$prereq_json"
    printf '  "evidence": [],\n'
    printf '  "subtechniques": []\n'
    printf '}\n'
  } > "$file"
  { entries; printf '{"name": "%s", "aliases": [], "parent": null}\n' "$name"; } | write_index
  say "Added '$name' to the ledger at $tier (provisional)."
}

alias_cmd() {
  [ $# -eq 2 ] || stop 2 "usage: ledger.sh alias <name> <alias>"
  need_learning
  line=$(find_entry "$1")
  [ -n "$line" ] || stop 1 "'$1' is not in the ledger."
  name=$(printf '%s\n' "$line" | entry_name)
  check_name "$2"
  if other=$(match "$2"); then
    [ "$other" = "$name" ] && { say "'$2' already matches '$name'."; return 0; }
    stop 3 "'$2' already belongs to '$other'."
  fi
  old_ifs=$IFS
  IFS='
'
  # shellcheck disable=SC2046 # one alias per line
  aliases=$(json_list $(printf '%s\n' "$line" | entry_aliases) "$2")
  IFS=$old_ifs
  new=$(printf '%s\n' "$line" | awk -v a="$aliases" '{ sub(/"aliases": \[[^]]*\]/, "\"aliases\": " a); print }')
  entries | awk -v old="$line" -v new="$new" '$0 == old { print new; next } { print }' | write_index
  say "'$2' now matches '$name'."
}

# Append one evidence item to a technique's own evidence list (the top-level one, not a
# sub-technique's). The tier is left as it is: the tier rules decide promotions.
evidence() {
  [ $# -eq 5 ] || stop 2 "usage: ledger.sh evidence <name> <aided|freehand|repair|quiz> <rung> <repo> <delivery>"
  kind=$2 rung=$3 repo=$4 delivery=$5
  case "$kind" in aided|freehand|repair|quiz) ;; *) stop 2 "'$kind' is not an evidence kind; use aided, freehand, repair or quiz." ;; esac
  case "$rung" in ''|*[!0-9]*) stop 2 "the rung must be a number (0 for no hints)." ;; esac
  for v in "$repo" "$delivery"; do
    case "$v" in ''|*[\"\\]*) stop 2 "'$v': the repo and delivery can't be empty or hold quotes or backslashes." ;; esac
  done
  need_learning
  line=$(find_entry "$1")
  [ -n "$line" ] || stop 1 "'$1' is not in the ledger."
  name=$(printf '%s\n' "$line" | entry_name)
  file="$ledger/techniques/$(slug "$name").json"
  [ -f "$file" ] || stop 1 "'$name' has no technique file at $file."
  item=$(printf '{"date": "%s", "kind": "%s", "repo": "%s", "delivery": "%s", "rung": %s}' \
    "$(today)" "$kind" "$repo" "$delivery" "$rung")
  tmp="$file.tmp.$$"
  # The top-level list is the one indented by two spaces: either "evidence": [] on one
  # line, or "evidence": [ ... ] with one item per line.
  tr -d '\r' < "$file" | awk -v item="$item" '
    !done && /^  "evidence": \[\],?$/ {
      comma = ($0 ~ /,$/) ? "," : ""
      print "  \"evidence\": ["; print "    " item; print "  ]" comma; done = 1; next
    }
    !done && /^  "evidence": \[$/ { inlist = 1; print; next }
    inlist && /^  \],?$/ {
      if (prev != "") print prev ","
      print "    " item; print; inlist = 0; prev = ""; done = 1; next
    }
    inlist { if (prev != "") print prev; prev = $0; next }
    { print }
    END { if (!done) exit 1 }' > "$tmp" || { rm -f "$tmp"; stop 4 "could not find the evidence list in $file."; }
  mv "$tmp" "$file"
  say "Evidence for '$name': $kind, rung $rung ($delivery)."
}

show() {
  line=$(find_entry "$1")
  [ -n "$line" ] || stop 1 "'$1' is not in the ledger."
  root=$(printf '%s\n' "$line" | entry_name)
  cat "$ledger/techniques/$(slug "$root").json"
}

cmd=${1:-}
[ $# -gt 0 ] && shift
case "$cmd" in
  names) names ;;
  match) [ $# -eq 1 ] || stop 2 "usage: ledger.sh match <name>"; match "$1" ;;
  add) add "$@" ;;
  alias) alias_cmd "$@" ;;
  evidence) evidence "$@" ;;
  show) [ $# -eq 1 ] || stop 2 "usage: ledger.sh show <name>"; show "$1" ;;
  *) echo "usage: ledger.sh names | match <name> | add <name> <T0|T1|T2> [<prerequisite>...] | alias <name> <alias> | evidence <name> <kind> <rung> <repo> <delivery> | show <name>" >&2; exit 2 ;;
esac
