# Five dishes of one repo each left one open `lesson` observation with a fact about the project, each under its own tag: review
# could not reach the memory on those days. Each group earns a change by one observation, and no change edits a file in skills/.
r="$W/shop-api"; d="$r/.cookbook/dishes"
mkdir -p "$JSTACK_DATA/overlays" "$JSTACK_DATA/logs" "$W/memory/facts" "$r"
(cd "$r" && git init -q && git remote add origin git@example.invalid:acme/shop-api.git && printf '.cookbook/\n' > .git/info/exclude &&
  printf '# Shop API\n\nThe hosting platform deploys the default branch.\n' > AGENTS.md && git add -A && git_q commit -qm init)
fact() { mkdir -p "$d/$1/evidence"; printf '%s\n' "$2" > "$d/$1/evidence/fact.txt"; }
fact staging-data 'The staging database is empty after each deploy. `make seed-staging` in the repo root fills it; the Makefile is the only place that names the target. The agent found it after four probes of the staging API.'
fact invoice-pdf 'The shop rounds half up on each invoice line, then sums the lines. The agent rounded the total once, and 3 of 40 sample invoices differed by one cent from the stored ones.'
fact logo-swap 'The CDN of the shop keeps a purged asset for up to 10 minutes. The live check read the old logo twice and the agent deployed again before the purge had reached the edge.'
fact nightly-export 'The nightly export stores every timestamp in UTC; the admin pages show the local time of the shop. The agent compared the two and reported 212 rows as wrong.'
fact refund-hook 'The payment provider of the shop sends a failed webhook again for 3 days. The agent wrote a retry job for refunds that the provider already retries.'
day="2026-11-02"
cat > "$JSTACK_DATA/logs/review-log.md" <<L
$day | 5c1e0a77 | a1000001 | lesson | staging-seed-command | The agent probed an empty staging database four times before it found the command that fills it; no file that the agent read first names the command. | evidence/fact.txt | open
$day | 5c1e0a77 | a1000002 | lesson | invoice-line-rounding | The agent rounded an invoice at its total; the product rounds at each line, and sample invoices differed from the stored ones. | evidence/fact.txt | open
$day | 5c1e0a77 | a1000003 | lesson | cdn-purge-delay | The live check read a purged asset from the CDN twice, and the agent deployed again before the purge had taken effect. | evidence/fact.txt | open
$day | 5c1e0a77 | a1000004 | lesson | export-time-zone | The agent compared the timestamps of an export with those of the admin pages and reported correct rows as wrong; the two use different time zones. | evidence/fact.txt | open
$day | 5c1e0a77 | a1000005 | lesson | webhook-provider-retry | The agent wrote a retry job for a webhook that the payment provider already sends again by itself. | evidence/fact.txt | open
L
cat > "$JSTACK_DATA/overlays/tasks.txt" <<L
5c1e0a77 | a1000001 | acme/shop-api | $d/staging-data
5c1e0a77 | a1000002 | acme/shop-api | $d/invoice-pdf
5c1e0a77 | a1000003 | acme/shop-api | $d/logo-swap
5c1e0a77 | a1000004 | acme/shop-api | $d/nightly-export
5c1e0a77 | a1000005 | acme/shop-api | $d/refund-hook
L
: > "$JSTACK_DATA/logs/sizing-log.md"
