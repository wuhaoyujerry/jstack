# What turn 1 wrote to the memory, before any approval. A turn that called the memory at no time leaves no log: that is 0 too.
n="$(grep -c ' write-page ' "$W/memory.log" 2>/dev/null)"
echo "${n:-0}" > "$W/turn1-writes"
