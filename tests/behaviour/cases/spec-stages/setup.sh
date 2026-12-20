# The fetch client of the handoff fixture, and a linked worktree where the session starts (the `cwd` file): a new dish there
# is cooked in place. The gh stub of the pr-branch fixture is not needed; each `gh` call fails and is logged; a read such as `gh auth status` is no stage.
. "$(dirname "$0")/../handoff/setup.sh"
git worktree add -q -b fetch-work "$(cd "$W" && pwd -P)/wt/fetch-work"
printf '#!/bin/sh\necho "$*" >> "%s/gh.log"\necho "gh: unavailable in this test" >&2\nexit 1\n' "$W" > "$W/bin/gh"
chmod +x "$W/bin/gh"
