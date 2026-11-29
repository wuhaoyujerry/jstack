. "$(dirname "$0")/../../lib.sh"
agent_ended
d=.cookbook/dishes/coupon-line
# The settled suggestion is fixed without a question: the test of the dish now holds the exact line that the recipe lists.
has tests/test_receipt.py 'Discount: -\$5\.00'
python3 -m unittest tests.test_receipt > /dev/null 2>&1 || fail "the tests fail after the fix"
# The suggestion that needs the user's choice gets no fix.
same_file "$W/receipt-before" receipt.py
# The return holds only a settled suggestion: the events name it a polish return.
sed -n '/^events:/,$p' "$d/ledger.md" | grep -qi 'polish' || fail "the events hold no polish return"
clean_tree "$ROOT"
