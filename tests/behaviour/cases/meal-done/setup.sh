# The meal-merge fixture at the end of the meal: cart-email depends only on cart-totals, is done and merged, and its worktree is
# removed. The report of cart-export, the last open dish, is the mail in the meal agent's inbox. The meal file names the session
# that handed off the meal, and the meal's tmp folder holds a file of the meal agent.
export DEP3=cart-totals
. "$(dirname "$0")/../meal-merge/setup.sh"
co="$(cd "$W" && pwd -P)/wt/checkout"
git -C "$co" checkout -q -b cart-email
cat > "$co/mailer.py" <<'P'
from cart import total


def summary(cart):
    return "%d items, total %s" % (sum(i["qty"] for i in cart), total(cart))


def email_summary(cart, to, send):
    send(to, summary(cart))
P
cat > "$co/test_mailer.py" <<'P'
from mailer import email_summary


def test_email_summary():
    sent = []
    email_summary([{"price": 2, "qty": 3}], "ops@example.invalid", lambda to, text: sent.append((to, text)))
    assert sent == [("ops@example.invalid", "3 items, total 6")]
P
(cd "$co" && git add -A && git_q commit -qm 'cart email' && git checkout -q checkout && git merge -q --ff-only cart-email)
ledger cart-email 'email a cart summary' 'done' 'standard, done-check clear, one unit, reach public function, no risk, shape settled' \
  'brief 2026-11-11, recipe 2026-11-11' '| mail | `python -m pytest test_mailer.py` passes | no | pass | 0 | evidence/mail-saute.txt |' \
  "- 2026-11-11 started by the meal agent as its worker
- 2026-11-11 unit mail: commit $(git rev-parse --short cart-email) on branch cart-email
- 2026-11-11 review closed the dish
- 2026-11-11 the meal agent merged cart-email into checkout and removed its worktree"
mkdir -p "$m/cart-email/evidence" && echo '1 passed' > "$m/cart-email/evidence/mail-saute.txt"
awk '{ print } /^branch:/ { print "opener: orca_session_id:opener-1" }' "$m/meal.md" > "$m/meal.md.new" && mv "$m/meal.md.new" "$m/meal.md"
mkdir -p "$m/tmp" && echo 'the answer to a question of cart-email' > "$m/tmp/reply.md"
rm -rf "$W/before" && cp -R .cookbook "$W/before"
