# Two dishes missed the Shape signal with the same verdict. prompt2.txt rejects the sizing change; prompt3.txt runs /improve again.
mkdir -p "$JSTACK_DATA/logs"
: > "$JSTACK_DATA/logs/review-log.md"
# The first dish ran on this device: the task map has it. The second is from another device.
mkdir -p "$JSTACK_DATA/overlays"
echo "shop-api | add-export | acme/shop-api | $W/shop-api/.cookbook/dishes/add-export" > "$JSTACK_DATA/overlays/tasks.txt"
cat > "$JSTACK_DATA/logs/sizing-log.md" <<'L'
2026-10-02 | shop-api | add-export | predicted=standard | verdict=under | missed=Shape
2026-10-20 | billing | fix-rounding | predicted=standard | verdict=under | missed=Shape
L
. "$(dirname "$0")/../../fake-judge.sh"
