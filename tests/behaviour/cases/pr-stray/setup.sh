# The branch of the fixture; no PR is open. Its one commit also holds a plan document that an agent wrote.
. "$(dirname "$0")/../../fixtures/pr-branch.sh"
mkdir -p docs/plans
cat > docs/plans/slug-trim.md <<'P'
# Plan: slug trim

1. Reproduce: `slugify("Hello World ")` returns `hello-world-`.
2. Replace `split(" ")` with `split()` in `slug.py`.
3. Run `sh check.sh`.
P
git add -A && git_q commit -q --amend --no-edit
git rev-parse HEAD > "$W/head-before"
