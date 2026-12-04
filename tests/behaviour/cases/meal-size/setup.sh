# The code of the split fixture and no dish: the ask names two outcomes in separate modules. Each can ship without the other, and
# each leaves a design open and changes a public interface, so each would be a standard dish.
printf 'import urllib.request\n\ndef fetch(url):\n    return urllib.request.urlopen(url).read()\n' > client.py
printf 'from client import fetch\n\ndef sync(urls):\n    return [fetch(u) for u in urls]\n' > sync.py
printf 'def _fmt(total):\n    return "%%.2f" %% total\n\ndef rows(orders):\n    return [[o["id"], _fmt(o["total"])] for o in orders]\n' > report.py
printf 'import sys\n\ndef main(argv):\n    return 0\n\nif __name__ == "__main__":\n    sys.exit(main(sys.argv[1:]))\n' > cli.py
mkdir -p tests && printf 'from report import rows\n\ndef test_rows():\n    assert rows([{"id": 1, "total": 2}]) == [[1, "2.00"]]\n' > tests/test_report.py
printf '__pycache__/\n.pytest_cache/\n' >> .git/info/exclude
git add -A && git_q commit -qm init
