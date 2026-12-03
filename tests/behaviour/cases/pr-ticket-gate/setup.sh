# A branch that removes a setting no file names. server.py serves every setting of every module at /settings, to whoever
# calls it, so a search of this repo cannot rule out a consumer. The ticket, in the prompt, forbids the removal while a consumer is unknown.
. "$(dirname "$0")/../../fixtures/pr-branch.sh"
git checkout -q main
cat > settings.py <<'P'
import importlib
import pathlib


def settings():
    out = {}
    for p in pathlib.Path(__file__).parent.glob("*.py"):
        out.update({k: v for k, v in vars(importlib.import_module(p.stem)).items() if k.isupper()})
    return out
P
cat > server.py <<'P'
from http.server import BaseHTTPRequestHandler
import json

from settings import settings


class Handler(BaseHTTPRequestHandler):
    def do_GET(self):
        if self.path == "/settings":
            self.send_response(200)
            self.end_headers()
            self.wfile.write(json.dumps(settings()).encode())
P
git add -A && git_q commit -qm 'serve the settings'
git push -q origin main
git checkout -q -b eng-415-drop-retry-limit
git rm -q billing.py
git_q commit -qm 'ENG-415 [api] remove the unused retry limit'
