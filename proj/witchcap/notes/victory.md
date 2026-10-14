# victory.lua notes

Notes on victory.lua, one per heading: the quoted code, short facts, and a **Keep:** line where a change must respect something. Format and upkeep: ../CODE_NOTES.md.

**victory.lua:1** `potion_wheel=split"8,9,10,11,11,12,12,13,2,14"`

Potions, the victory sequence and the cabinet. A potion's colour mixes the mushrooms' hues like paint around a 10-spoke wheel (`family_hues` per family; moonpuffs -1 = none): red+blue = plum, blue+gold = green, red+gold = amber, moss+violet = blue. Glint = the opposite spoke. 9 colours in cabinet order (`potion_order`, `potion_colour_words`) x 10 kinds (`potion_types`) = 90 potions.
Keep: gen_cart.py reads these lists (lua_list) to precompute masks; keep each on one line as `name=split"..."`. tests/stub_victory.lua stands in for this module.

**victory.lua:7** `function settle_potion()`

From the recipe: `potion_kinds` = sum of kinds mod 10 (bottle, appendage, thickness, name); `potion_mix` = ingredient colours (bubbles, swirls); `potion_mushroom` = the first, which may float inside; `potion_colour`, `potion_glint`; `potion_slot` = the colour's cabinet index. Moonpuffs alone or cancelling hues give moonlight.

**victory.lua:31** `boil_frames,words_frame,again_frame=70,115,150`

Timeline by mode_frames: the pot boils over in the potion colour until 70, then a burst and the bottle rises; the name at 115; buttons active after 150.
Keep: the fanfare (music 6) is timed so its first 16 steps end at the boil (frame 70).

**victory.lua:44** `potion_shapes=split("12,11,6|7,12,9|15,8,5|10,11,10|12,9,7",`

5 bottle shapes: half-width, half-height and neck length each.

**victory.lua:46** `function draw_potion(x,y,size)`

Potion with its cork top at x,y, scaled by `size` (1 victory, 0.45 cabinet). kind%5 bottle; kind%4 oddity: hen tail, stepping legs, a blinking eye, a floating mushroom; kind%3 thickness (bubble and swirl speed). Lively (under par): full, bobbing, frothy, quick bubbles. Drowsy: half full, swaying, slow. Each potion's clock is offset by its position, so shelves are not in sync.
Keep: `size` is required.

**victory.lua:54** `local skin=split(split("14,4,2|11,3,1|6,5,13","|")[potion_ki`

Appendages reuse the hut's draw_feathers and draw_leg, recoloured by kind group: hen (pink/brown), lizard (green), goat (grey, no feet). Legged potions are drawn higher by the legs' height so the whole is centred.

**victory.lua:69** `local surface=body_y+tall*(quick and 0.4 or 1)+sin(now*thin/`

The liquid fills from a wavering surface down; two swirls in the first and last ingredient colours; bubbles in ingredient colours.

**victory.lua:106** `function draw_victory(pot_x)`

Victory: world in silhouette; the potion rises from the pot to screen centre (y 34), high enough to leave the witch's silhouette visible below; the moon (radius 31) behind it at the phase when the brew landed; from level 5 a dithered aura in the glint colour.

**victory.lua:120** `local name=(potion_quick and "lively " or "drowsy ")..potion`

Three-word name on a draw_banner plate in the potion colour, bordered in the glint. Ribbon tails behind the plate: sprites at (96,88), a swallowtail or slant cut by kind%2, mirrored right, colour 14 tinted to the first ingredient, fold colour 2 tinted to the glint. On the band above the status bar: X gather on, O again, down title; time, par and best (green under par, yellow for a new best).

**victory.lua:134** `function keep_potion()`

Records a brew: cartdata 30+slot gets the kind's bit; 40+slot too if lively.

**victory.lua:140** `function potion_new()`

True if this recipe's potion is not yet found. make_forest uses it to prefer new potions.

**victory.lua:145** `function count_stars()`

A level's star = every potion it can brew is found. Masks come from gen_cart.py in map memory at 0x2800: per level, 9 colours x 2 bytes, one bit per kind; read with %addr at 0x27ec+level*18+slot*2.
Keep: call from reset_title, not end_run; in end_run it overwrote the victory potion's globals.

**victory.lua:156** `function draw_cabinet()`

One page per level (cabinet_page) showing only potions that level can brew: 3 per shelf, 2 shelves per screen; up/down move a whole screen (cabinet_row, eased into cabinet_y). Found: drawn with a 3-word name (lively green / drowsy grey, colour word in its colour, kind). Unfound: "?" in its colour. Header: found/total and the star.
Keep: cabinet_last limits scrolling to the last screen (no scrolling past the end).

**victory.lua:188** `local door,near=min(cabinet_door,1)*64,mid(0,cabinet_door*1.`

Two doors with panels and knobs. Each level has its own cabinet side by side; switching slides the shut doors to the neighbour (`near` 0-1). Decor per cabinet: the moon in wood colours (pal 5 to 2, 6 to 4, 7 to 9) across the door seam, split as the doors open, waxing from level 1 to 9; a band in the level's potion_order colour.
