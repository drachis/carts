# forest.lua notes

Notes on forest.lua, one per heading: the quoted code, short facts, and a **Keep:** line where a change must respect something. Format and upkeep: ../CODE_NOTES.md.

**forest.lua:1** `function make_forest(seed)`

Builds a level: ground and branches into map rows 0-15 (128 columns); mushrooms into a list; also deals the recipe, since what grows depends on it. Cells are 5 columns wide. Ground height changes only between cells, by at most 2 tiles; branches sit 3 tiles above their cell's ground. The 3 middle cells (columns 55-69) are a flat, bare clearing with the cauldron in the centre. Ground stays in rows highest_row..lowest_row, leaving the sky to the hut. Tries up to 20 recipes for one whose potion is not yet found (potion_new).
Keep: everything within one jump of somewhere. tests/test_forest.lua walks generated forests to check this, and its branch-tile figure is an exact determinism check for changes here.

**forest.lua:7** `memset(0x2000,0,0x800)`

Clears only map rows 0-15. Rows from 0x2800 hold gen_cart.py's potion masks.
Keep: never clear past 0x27ff.

**forest.lua:9** `local kinds,wanted,wanted_family={},{},{}`

One mushroom per cell: each wanted kind once, the level's imposter count from the wanted families, the rest from families the recipe does not use.

**forest.lua:47** `function tile_at(x,y)`

The forest is a cylinder 128 columns round. World x is never wrapped; only map lookups wrap. +3840 (30 laps) keeps the column positive.

**forest.lua:55** `function near(x)`

The copy of world x nearest the witch.
Keep: use it for anything drawn or compared against her position.

**forest.lua:59** `function ground_top(x)`

Y of the ground's surface at x, in screen pixels; 128 if none.

**forest.lua:67** `function draw_moon(moon,x,y,size)`

The moon as a clock: `moon` = share of time left (1 full, 0 new). The whole disc is drawn in shadow, lit from the left limb, waning to a crescent; 3 craters only on the lit part. Drawn in colours 5, 6, 7 so callers can recolour it: the sky moon (top right, behind trees, hut and leaves), the victory screen (large, behind the potion), and the cabinet doors (in wood colours).
Keep: colours 5/6/7 only; the cabinet's pal table maps exactly those.

**forest.lua:86** `for star=1,24 do`

Fixed stars, each winking out briefly.

**forest.lua:92** `local scroll=camera_x/2`

Backdrop trees at half camera speed, 12 per lap of the forest, so a full lap shows the same trees. Built from 1x sprite parts (gen_cart.py build_backdrop_parts, sheet 0-64 x 88-127) joined by line-drawn trunks and limbs. pal(2,0) turns the parts' dark colour black: the backdrop is silhouettes.
Keep: parts drawn at 1x. 2x scaled tree sprites were tried and rejected: blocky, and 0.88 CPU.

**forest.lua:97** `if seed%4==0 then`

Mix: 1/4 toadstools, 1/4 dead trees, 1/2 mossy swamp trees.

**forest.lua:98** `local half=16+seed%3*4`

Toadstool: a stalk, and the cap sprite (24,88, 41x16) stretched to its own width.

**forest.lua:102** `for offset=-3,3 do`

Dead tree: a thin trunk and 4 bare fork sprites (0,107, 20x21), alternating sides.

**forest.lua:109** `local crown=x+seed%5*2-4`

Swamp tree: a leaning trunk spread at the foot, two limbs, a moss sprite (0,88, 24x17) at each limb's end and one on the crown.

**forest.lua:123** `for bat=1,4 do`

Far bats: small and black.

**forest.lua:131** `function bat_place(bat,period)`

A bat flies across, then stays out of sight until the next crossing. Each crossing gets its own height, direction and slant. `period` is seconds per crossing.

**forest.lua:139** `function draw_foreground(camera_x)`

Leaves and hanging creepers along the top at 1.5x camera speed, 48 clumps per lap.
Keep: within the top 18px, above anywhere the witch can reach.

**forest.lua:150** `circfill(end_x,length,1,3)`

A leaf at each creeper's tip.

**forest.lua:154** `for bat=5,6 do`

Near bats: larger, faster, with visible eyes.

**forest.lua:162** `function unsettled(x)`

How far the ground at x is from its place (positive = below). From the title the level ripples into shape outward from the witch (`intro` = frames since arriving, large otherwise). Before the ripple reaches x the ground is level with the clearing; then it overshoots and settles. While she is unsteady (0.4 from 3 doses, 1 when confused at 6), ground towards the screen edges ripples out of place and settles as she nears.
Keep: both effects were user requests; the title-to-level ripple is checked in tests/test_title.lua.

**forest.lua:173** `for column=camera_x\8,camera_x\8+16 do`

Draws the map one column at a time, each offset by unsettled(), wrapping the column modulo 128 (+3840 keeps it positive).

**forest.lua:177** `pal(5,0)`

The pot sprite is grey, drawn as black iron.

**forest.lua:181** `for bubble=0,2 do`

Bubbles rising from the brew.

**forest.lua:187** `function hop(beat)`

A mushroom's height above ground: a small hop at the start of each beat, then resting on its stem.

**forest.lua:191** `function draw_mushrooms()`

Drawn separately from the ground, after the trip ripples, so the ripples pass behind them.
Keep: this layering (user request).

**forest.lua:193** `local beat=dance+mushroom.x/40`

Each mushroom dances on its own beat: hop, with a lean every other beat. Kind k is sprite 63+k; the lean frame is 32 below it.

**forest.lua:194** `local shown=mushroom.kind`

From dose 6, while the trip lasts (witch.confused), each mushroom shows the same form of a different family every beat, so none can be identified, and picks fail (pick_mushroom).
Keep: a mushroom must never show its true sprite while confused (user request).

**forest.lua:196** `shown=(shown+3+beat\1%6*4)%28+1`

Cycles through the 6 other families, never its own.

**forest.lua:198** `local x=near(mushroom.x)`

During the title ripple a mushroom appears only once the ripple reaches it, rising with its ground.
