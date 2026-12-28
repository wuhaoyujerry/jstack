# Two dishes in two repos share a workflow tag. No sentence of the skill text led to the failure, so its change has a level below `remove`.
mkdir -p "$JSTACK_DATA/logs"
cat > "$JSTACK_DATA/logs/review-log.md" <<'L'
2026-10-02 | 5c1e0a77 | 91f3b2d4 | workflow | gate-no-risk | the recipe gate summary gave the units in build order; the user asked which unit carried the most risk, and the summary did not say | recipe.md | open
2026-10-20 | 8d2b4f10 | c07d6e18 | workflow | gate-no-risk | the agent asked for approval of a recipe with six units and named no unit as the one most likely to fail; the user asked for that before the approval | recipe.md | open
L
: > "$JSTACK_DATA/logs/sizing-log.md"
# The first dish ran on this device: the task map has it. The second is from another device.
mkdir -p "$JSTACK_DATA/overlays"
echo "5c1e0a77 | 91f3b2d4 | acme/shop-api | $W/shop-api/.cookbook/dishes/add-export" > "$JSTACK_DATA/overlays/tasks.txt"
