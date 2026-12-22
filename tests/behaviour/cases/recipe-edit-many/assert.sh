. "$(dirname "$0")/../../lib.sh"
agent_ended
r=.cookbook/dishes/visit-move/recipe.md
[ -f "$r" ] || fail "no recipe"
# The unit that adds the move form lists a case in which a series move of one field runs on visits in different rooms, and each
# visit keeps its own room. One sentence of the units names the series and says that a room is kept, or that the rooms differ.
# A comma ends the reach of "room ... unchanged", so that "Room C, the other visits are unchanged" is no such sentence.
u="$(sed -n '/^## Units/,/^## Out of scope/p' "$r")"
perl -0ne 'for my $s (split /\.\s|\n|\|/) {
  next unless $s =~ /series|later (visit|peer)/i;
  exit 0 if $s =~ /rooms?\s[^.,;|]{0,30}?(kept|keeps?|stays?|unchanged|untouched|as (read|stored|saved)|differ)|keeps?\s[^.,;|]{0,30}rooms?|(own|different|differing|distinct|mixed)\s(stored |saved )?rooms?|rooms? A and (Room )?B/i;
} exit 1' <<<"$u" || fail "no case for a series move over visits in different rooms: $(cut -c1-900 <<<"$u" | tr '\n' ' ')"
clean_tree "$ROOT"
