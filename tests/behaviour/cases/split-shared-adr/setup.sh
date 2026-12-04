# The split fixture, where the decision that binds both parts is marked ADR and its alternatives are an open fact.
export DECISIONS2='- The report rows take an optional minimum total; orders below it are left out.
- A new export command takes a minimum total and a path, and writes the rows as CSV.
- Both parts use the standard library only. ADR'
. "$(dirname "$0")/../../fixtures/split.sh"
awk '{ print } $0 == "## Open facts" { print "- Standard library only, alternatives: the `requests` and `tenacity` packages. Reason for the choice: the tool is copied as plain files to hosts that have no package installer." }' "$s/brief.md" > "$s/brief.md.new" && mv "$s/brief.md.new" "$s/brief.md"
grep -q 'no package installer' "$s/brief.md"
