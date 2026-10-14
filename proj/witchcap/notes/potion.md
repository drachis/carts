# potion.lua notes

Notes on potion.lua, one per heading: the quoted code, short facts, and a **Keep:** line where a change must respect something. Format and upkeep: ../CODE_NOTES.md.

**potion.lua:1** `family_colours=split"8,12,10,7,13,11,4"`

The recipe and picking. Kinds 1-28: 7 families x 4 forms, kind = family*4+form+1. Forms in a family look alike; each run's recipe names its own kinds, and the family's other forms are the lookalikes. Exactly one of each wanted kind grows. Slot states: 0 wanted, 1 in basket, 3 flying, 2 in pot. Nothing is ever taken back out. This list is each family's main colour: redcaps, bluecaps, goldcups, moonpuffs, duskbells, mosshoods, morels.
Keep: these colours are distinct from the hut legs' pink (user recoloured them to tell apart).

**potion.lua:3** `function new_recipe()`

level_wanted kinds, all different, at most 2 per family. One random family is left out of every recipe, so something is always plainly unwanted.
Keep: gen_cart.py potion_masks mirrors these rules to precompute each level's potions; change both together.

**potion.lua:18** `function say(text,colour,drifts)`

Words over the witch. With `drifts` they are released where said and waft away letter by letter; otherwise they follow her.

**potion.lua:23** `function slot_in(state,kind)`

The first recipe slot in `state` (nil = any) of `kind` (nil = any).

**potion.lua:35** `if wanted and witch.confused then`

While confused even a correct pick poisons her. Since it was the only one of its kind, an unwanted mushroom elsewhere turns into that kind; if none is left, she keeps it.
Keep: eating everything must never complete a level (tests/test_greed.lua).

**potion.lua:48** `burst(witch.x,witch.y-6,"12,10,1.2,5,7,0.7")`

Correct pick: gold and white sparks.

**potion.lua:51** `witch.dose=witch.poison>0 and witch.dose+1 or 1`

Wrong pick: a green burst and a view jolt. Costs time only; the basket is safe. Another within the 11s poison raises the dose (no cap) and restarts the 11s; after 11s clean, the next is dose 1. The 9th wrong pick is still eaten and starts the sit (user); no picking while sat.
Keep: dose thresholds: 1 ripples, 3 witch colours and soft ripple, 6 shape-shifting and screen-edge ripple, 9 sit (user-specified).

**potion.lua:63** `function deliver()`

At the pot the basket empties: each mushroom flies in turn. Counts anywhere over the pot's column, in the air too.
Keep: column-based (pot is 24 wide, broom 3.2px/frame) so she cannot overshoot on the broom (user). Returns true once every recipe slot has landed.
