# Witchcap code notes

Reference for an AI working on this cart: what the code does and what to
keep when changing it. The cart's Lua has no comments (PICO-8 caps a cart
at 65535 characters as well as 8192 tokens, and comments cost characters),
so everything a comment would say is here.

**Format.** One section per module. Each note is headed

    **module.lua:N** `start of line N`

The quoted code is what the note is about; N is where it was last seen.
The body is short facts about that code. A **Keep:** line is a constraint
for future changes: behaviour the user asked for or tuned, or something a
test or another module relies on. Notes are in line order within a section.

**Using them.** Before changing a function, grep this file for the module's
name, or for the function's name in a quote, and read the notes in that
range. Many record behaviour the user tuned over several rounds (the hut's
gait above all), which the code alone does not show.

**Keeping them right.** Change a note in the same commit as its code.
`py notes_lines.py` checks that every heading's quote is still on its line;
`py notes_lines.py --fix` moves headings whose code only moved; a quote
found nowhere means the code changed, and the note and its quote need
rewriting by hand. A new note's heading is given its quote by
`py notes_lines.py --anchor`. `py run_tests.py` fails if a note is stale
or a comment is back in the Lua.

## data.lua

**data.lua:1** `function parse_record(text,separator,into)`

Parses `key=value` lines into a table (or `_ENV`, for globals). All tuning lives in the string below it. Speeds are pixels per frame at 60fps.
Keep: tuning as data in this string, not as Lua assignments; it is the cheapest form in tokens. Witch and hut starting tables use parse_record too.

**data.lua:53** `level_wanted,level_imposters,level_par=split(level_wanted),s`

Per-level lists for 9 levels: mushrooms wanted, imposters grown (other forms of wanted families), par in seconds. The rest of the 22 mushrooms are from unused families. All levels share level_seconds (60).
Keep: pars at about 2x the tests/pace.lua bot's on-foot time (5 17 21 27 29 29 29 29 29s), tighter on levels 7-9, which differ only in par. gen_cart.py reads level_wanted to precompute each level's potions.

## effects.lua

**effects.lua:1** `function reset_effects()`

Sparks (pixel, velocity, life), view shake, the mushrooms' dance beat, the trip aura, and flights (recipe slots flying to the pot). A flight's frame counts up from below 0, so several leave in turn, and it lands at flight_frames.

**effects.lua:5** `function burst(x,y,sets,tint)`

`sets` is a string of count,colour,speed triples, so a multi-colour burst is one call. Colour -1 means `tint`.
Keep: the string form; it replaced several calls to save tokens.

**effects.lua:18** `function pot_mouth()`

The cauldron's mouth in world pixels: where bursts and flights aim.

**effects.lua:24** `dance+=dance_pace+(dance_poisoned-dance_pace)*witch.trip`

Dance tempo: 2 beats/s, 6 while poisoned. Faster beats make mushrooms harder to tell apart.
Keep: no faster with more doses; above this it stops reading as a dance.

**effects.lua:25** `aura+=((witch.poison>0 and max(witch.trip*min(witch.dose,9),`

Ripple strength, 0-9: trip x dose, eased. Floors at a faint 0.6 while any poison remains.
Keep: eased, so another mistake deepens the ripples instead of restarting them (user request). Ripples continue faintly until the 11s poison clears.

**effects.lua:52** `local share=flight.frame/flight_frames`

A delivered mushroom arcs from her pocket to the pot.

**effects.lua:60** `trip_wheel=split"2,5,0,8,3,15,6,13,4,14,9,11,12,7,10"`

The trip recolours, never moves pixels: rings spread from the witch and shift colours round this wheel, which turns over time. Index = colour, value = what it becomes. Three cycles keep brightness, so outlines survive: darks (0,1,2,5,3), mids (4,8,13,12,11,9), pales (6,7,10,15,14).
Keep: the status bar is drawn after the trip, so the recipe stays readable.

**effects.lua:63** `function turn_colours(steps)`

Sets the draw palette to `steps` steps round trip_wheel.

**effects.lua:71** `function draw_trip()`

Ripples like rings on water: up to 4 at once, a quarter-spread apart, born at the witch, thinning outward, then gone. More aura means more rings, thicker and wider: 3x her size at dose 1, 5x at 9.
Keep: rings only spread outward and fade, never shrink back (user request). Never screen-wide; a circle wider than the screen shows as a flat band (an old horizontal-banding bug). The trip never shakes the view.

**effects.lua:73** `poke(0x5f54,0x60)`

Uses the screen as the sprite sheet (0x5f54), so each ring row is copied onto itself through a shifted palette: two spans per row (left and right of the hollow), or one where the row misses the hole.

**effects.lua:77** `local strength=mid(aura-ring*2.25,1)`

Each further ring appears about 2.25 aura later.

**effects.lua:79** `local spread=(t()/1.5+ring/4)%1`

The ring's progress through its spread, 0-1.

**effects.lua:82** `turn_colours(t()%15*4+ring*2+1)`

15s is a whole number of turns of the wheel, so the cycle has no jump.

**effects.lua:85** `local half=sqrt(outer*outer-across)\1`

Whole pixels, so each row copies exactly onto itself.

## forest.lua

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

## hut.lua

**hut.lua:1** `function reset_hut()`

Baba Yaga's hut: a giant backdrop companion on chicken legs. It never touches gameplay. `x` is its middle in world pixels; `body_x` is the drawn body, eased after it. Fields: `sway`/`sway_speed` lantern swing; `rise` body lift over higher ground (<=0); `walk` speed; `going` set off; `settle` frames left settling onto a footfall; `since` frames since one; `last_foot` last foot down; `her_pace` her eased speed; `seen_x` her last x; `still` frames she has stood still; `smoke` puffs in world space; `chimney_x/y` the last drawn chimney top; `sink` how far the body hangs off its legs.
Keep: before any change here, record tests/hutcheck.py's per-frame state and screen checksums and compare after; the gait took many rounds of user tuning. The legs log and plot (tests/test_turns.lua, plot_legs.py) show foot placement.

**hut.lua:11** `local away=witch.x-(mode=="brewed" and 14 or 0)-hut.x`

Target: the witch under its middle; after a brew, 14px left of her, so its feet do not hide her silhouette. Lazy: sets off only beyond hut_lazy and keeps going until within 3.

**hut.lua:16** `local fastest=min(hut_run,max(hut_speed,hut.her_pace*1.3+0.4`

Heavy giant: slow to accelerate unless left behind (then it surges), decelerates sooner so it stops where it means to, and never faster than her pace needs (on a drunk broom she walks, so it walks).
Keep: "giant and intentional", not nervous (user).

**hut.lua:20** `local walk=hut.walk*(1-hut.settle/16)*(1-abs(hut.facing-hut.`

Moves in heaves: nearly stops as each foot lands and its weight settles, then pushes on. Turns on the spot, barely moving; turns only once truly walking the other way (|walk| > 0.7), over about 1.5s.

**hut.lua:24** `hut.sway_speed=(hut.sway_speed+(-walk*lantern_trail-hut.sway`

Lantern: a sprung pendulum that trails by walk speed and swings past plumb when speed changes. Tested in tests/test_title.lua.

**hut.lua:26** `local running=mid(0,(abs(hut.walk)-hut_speed)/(hut_run-hut_s`

Run amount, 0 walking to 1 flat out. Step time drops from hut_step_frames to 14.

**hut.lua:30** `local standing_x,mirror=hut.x+foot.hip*4,2*hut.x-other.x`

A standing foot's place: mirror the other foot across the middle (weight between them) if that gives a sensible spread, else its own hip place.
Keep: independent of the witch; a planted foot never moves because she comes near (it would look weightless).

**hut.lua:32** `if foot.step>0 then`

A swinging foot travels with the hut and hurries if the hut speeds up. Its landing spot is fixed at lift-off. Each footfall jolts the lantern and starts a settle (less when running, none flat out).

**hut.lua:41** `elseif other.step>0 or hut.settle>0 then`

A foot lifts only while the other is planted and settled.
Keep: never both feet up (tests/test_turns.lua counts frames with both up and requires 0).

**hut.lua:42** `elseif abs(hut.walk)>0.2 and number!=hut.last_foot and (hut.`

Walking: feet alternate, including through a turn; a foot waits until the middle is over or past it. It lands as far ahead of where the middle will be as the other foot is behind (`carried` = walk x step time is counted once), 12-24 ahead (48 flat out), never within 12 of the other foot. When stopping, it lands at its standing place.
Keep: the foot that just landed never lifts again next (it read as a misplaced foot being moved; test_turns counts re-steps and requires 0). Do not count the hut's motion twice in the landing; that caused feet stepping together.

**hut.lua:49** `local off_it=clear_of_mushrooms(foot.x,standing_x)`

Stopped: feet return under the body, alternating, or the same foot again after a pause (since > 40). After the witch stands still at a mushroom for 2s (still > 120), a foot hiding it steps off.

**hut.lua:58** `local ground=(ground_top(hut.feet[1].x)+ground_top(hut.feet[`

Over ground higher than the clearing the body lifts by that much; legs keep their length (no crouch). Over lower ground it stays put.

**hut.lua:60** `if rnd()<0.05 then add(hut.smoke,{x=hut.chimney_x,y=hut.chim`

Smoke: about 3 puffs/s, released into world space at the chimney top, rising slowly and drifting right whatever the hut does.
Keep: puffs are growing circles (3+age/60), not sparks; the user missed the puffiness when it was changed.

**hut.lua:69** `function draw_limb(x0,y0,x1,y1,from_radius,to_radius,colour,`

A solid tapered limb: overlapping filled circles from one radius to the other, first in `edge`, then 1px smaller in `colour`, leaving a dark outline. Solid, so nothing shimmers.

**hut.lua:79** `function draw_leg(hip_x,hip_y,foot_x,ankle_y,bend,size,toes,`

Two-bone IK hen leg at `size`: a brown thigh and a pink shank, each hut_bone long. The knee bends backwards by `bend` (the hut's turn, so knees pass straight through a turn); feathers at the knee. Foot sprite (96,64): toes spread (0), half curled (8), clenched (16); ankle 13px in from the heel. `toes` nil means no foot (goat legs).
Keep: shared with potion appendages (draw_potion), which recolour colours 14/4/2.

**hut.lua:93** `function draw_feathers(x,y,turn,size)`

Hen's tail: 3 swaying feathers from x,y at `size`. Shared with potions, recoloured the same way.

**hut.lua:100** `function clear_of_mushrooms(x,from)`

Moves a foot position out to hut_clearance from the mushroom the witch stands at (towards `from`), so a pink foot does not hide it. After a brew the witch herself counts as the mushroom. Not on the title.
Keep: only that one mushroom, and only after she has stood still a while. Feet may land on mushrooms while walking; avoiding all of them made strides absurdly long (user).

**hut.lua:112** `function draw_hut(camera_x,ground_y)`

Feet stand on the forest's ground, or on the title on the flat line `ground_y`.

**hut.lua:114** `local flipped,square,sink=turn<0,abs(turn),0`

No floating: the body hangs from planted legs of fixed length (44 under load, hip 30 above ankle). Over a planted foot it is at full height; as the leg slants the body drops up to 8, then rises over the next foot.
Keep: the user flagged floating and reaching more than once.

**hut.lua:122** `local floor_y=hut_floor+hut.rise+square*3+hut.settle/3+hut.s`

The floor rises with the turn and dips onto each footfall.

**hut.lua:126** `draw_leg(x+foot.hip*square+side*15*(1-square),floor_y-4,foot`

From the side the hips nearly overlap; face-on they are apart, and the leftmost foot's leg is the left one, so legs never cross in a turn. A stepping foot lifts in a low arc.

**hut.lua:130** `local side_width,front_width=42*square,48-20*square`

Body box at three-quarters: a side wall (42 long, one window) as wide as the turn allows, and a front wall (48 face-on, narrower at three-quarters) at the end it walks towards. The wall sprites' facing edge columns are left off so the walls meet without a gap (checked in tests/test_turns.lua).

**hut.lua:138** `draw_feathers(back_x,eave_y,turn,1)`

The hen's tail at the back, behind everything. The user liked it; keep it.

**hut.lua:139** `local chimney_x=back_x+turn*8*square`

Crooked stone chimney over the back: 4 courses, each offset further, leaning back. Facing left it is on the far slope, drawn before the roof so only its top shows; facing right, on the near slope after the roof.
Keep: always on the back side (user).

**hut.lua:152** `for puff in all(hut.smoke) do`

Smoke drawn at its world position.

**hut.lua:157** `for y=top_y,eave_y do`

Thatch roof: low, broad, widening downward, covering the wall tops down to just above the windows (one storey: only roof and chimney above the windows); rounded ridge; dark and pale straw strands from ridge to eave with ragged ends.
Keep: no orange or yellow in the roof; on the title silhouette only those and white show through.

**hut.lua:166** `local root_x=front_x+front_width/2`

Lantern on a wooden prow with a brace, like an angler fish's light or a tavern sign; it hangs on a chain from the tip. The prow juts ahead at three-quarters and retracts until face-on, when the lantern hangs over the door.

**hut.lua:174** `fillp(0x5a5a.8)`

Lantern light: a breathing dithered amber halo and a flame flickering white and yellow.

**hut.lua:180** `for pane=-1,1,2 do`

The lantern is the hen's head: only the pane on the facing side is lit, as an eye; both are dark face-on mid-turn.
Keep: no beak, comb or wattle; removed at the user's request.

## main.lua

**main.lua:1** `cartdata("witchcap_1")`

The game loop, screens and HUD. `mode`: "title", "play", "brewed" (delivered in time) or "cold" (time ran out). 9 levels; brewing `level` unlocks the next, up to `unlocked`. Cartdata: 1 = unlocked; 10+level = best time in frames (0 = never brewed); 31-39 = potions found per colour; 41-49 = found lively.
Keep: the cartdata layout; players' saves depend on it.

**main.lua:9** `function start_run(from)`

`from` is the mode the run starts from (nil = from scratch). `intro` counts frames since arriving from the title, when the level ripples into shape (unsettled).

**main.lua:14** `local shift=witch.x-was+(from=="title" and title_view-64 or `

The hut is not reset. It shifts by the witch's move, so it keeps its screen place and mid-step pose (title view offset title_view, game view 64) instead of striding in.
Keep: on level 1 the hut starts where it stood on the title (user; checked in tests/test_title.lua).

**main.lua:19** `foot.to_x=(foot.to_x or 0)+shift`

Shifts a swinging foot's landing spot too.

**main.lua:21** `for puff in all(hut.smoke) do puff.x+=shift end`

Shifts its smoke too, and resets where it last saw her.

**main.lua:32** `function play_music(pattern)`

Starts a music pattern only if it is not already playing, so callers can request one every frame. Music keeps channels 0-2; channel 3 is left for sound effects. Patterns (gen_cart.py MUSIC): 0 forest tune; 4 title lullaby; 6 brew fanfare, continuing into the 7 glow loop; 8 cold dirge; 9, 11, 13 trip stages 1-3; 15 sit; 16 wearing off.
Keep: patterns use only 3 channels. tests/test_boot.lua checks which pattern each screen and trip stage plays.

**main.lua:41** `function choose_level()`

Up/down choose among unlocked levels on the title and after a cold pot. Left/right are for moving, so not used here.

**main.lua:45** `function level_text()`

"level N", with PICO-8's down arrow (131) when lower is possible, up arrow (148) when higher, and a star (146) when all its potions are found.

**main.lua:80** `play_music(witch.poison<1 and 0 or witch.sat and 15 or witch`

Music follows the trip: no poison = forest tune; sitting = sit; trip over but poison remaining = wearing off; else stage by dose: 1-2 stage 1, 3-5 stage 2, 6+ stage 3.

**main.lua:86** `elseif frames_left==0 and #flights==0 then`

Time up only when no delivered mushroom is still in flight.
Keep: a delivery started at or before 60s still completes the level (user).

**main.lua:96** `if mode_frames>(mode=="brewed" and again_frame or 30) then`

Buttons are ignored until the end screen has been visible a moment.

**main.lua:98** `if mode=="brewed" then level=min(level+1,unlocked) end`

After a brew: X next level, O replay the same level, down to the title.

**main.lua:111** `return flr(frames/6)/10 .."\147"`

Times show with PICO-8's hourglass glyph (147) as the seconds sign.

**main.lua:125** `function draw_hud()`

The status bar along the bottom over the earth: recipe, pot direction, level, broom, clock. The sky stays clear for the hut and moon.

**main.lua:130** `if slot.state>0 then`

Recipe slot colours: yellow in the basket, green in the pot.

**main.lua:134** `local away=near(cauldron_x)-witch.x`

Pot direction: a small cauldron in a green glow, with an arrow on the side the pot lies.

**main.lua:144** `print("l"..level,83,121,6)`

The level, between the pot and the broom.

**main.lua:145** `local rested=1-witch.broom_wait/broom_rest`

Broom icon with a recharge bar under it, grey while resting.

**main.lua:167** `draw_banner("the pot went cold",8,5,"\151 try again "..level`

Cold screen via draw_banner (shared with the victory screen): X retries; up/down choose another unlocked level. Shows how many were delivered.

**main.lua:179** `draw_backdrop(camera_x,frames_left/60/level_seconds)`

Draw order, back to front: stars, moon, trees, far bats; the hut; the world; the trip; mushrooms and witch; effects and words; the leaves and near bats; the HUD.

**main.lua:180** `if mode=="brewed" then silhouette() end`

After a brew the world is a silhouette (effects.lua silhouette: colours 1-15 to black except 7, 9, 10), so only windows, lantern and potion glow show. It is reapplied after draw_trip, which resets the palette.

**main.lua:182** `local view_x,view_y=camera_x+rnd(shake/4)-shake/8,rnd(shake/`

The world is drawn view_drop px down, leaving room to shake.

**main.lua:186** `draw_trip()`

Trip ripples over sky, hut and ground, behind mushrooms and witch.
Keep: this layer order (user request).

**main.lua:193** `if message_frames>0 then`

Speech above the witch, in world space.

**main.lua:198** `x,y=message_x+age*0.35+sin(age/50+letter/7)*2,`

Drifting speech ("hee hee hee"): released where said, each letter rising and drifting right like smoke, slightly out of step with the one before.

## potion.lua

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

## title.lua

**title.lua:1** `function reset_title()`

Title screen, built of independent pieces that draw_title calls back to front. The scene is the game's own hut walking forever after a point moving right (`witch` is only that point), with the swamp scrolling past. Also counts stars and starts the lullaby.
Keep: tests/stub_title.lua stands in for this module in carts that do not need it.

**title.lua:6** `local start=witch.x-title_pace*hut_keenness`

Places the hut where it would be had it always been walking.

**title.lua:10** `title_family=flr(rnd(7))`

The mushroom family shown along the bottom this visit.

**title.lua:11** `for frame=1,120 do update_title() end`

2s of walking before the first frame, so it opens mid-stride.
Keep: the hut must not step-together on the title (tests/test_title.lua checks each landing passes the other foot).

**title.lua:17** `if btnp(4) then cabinet_open=not cabinet_open end`

O toggles the potion cabinet. Inside: up/down page a screen of shelves, left/right change level.

**title.lua:22** `local far=cabinet_open and 2.4 or 1`

cabinet_door: 0 open, 1 shut, and beyond 1 while shut and switching levels: still to 1.72 (0.2s), sliding to the next cabinet until 2.34, page turns at 2.4 (door back to 1, then opening).
Keep: doors close fully, pause, slide, then open (user).

**title.lua:27** `function draw_title_hut(camera_x)`

The hut as a black silhouette; only window and lantern yellows and oranges and bone white show.

**title.lua:34** `function draw_title_mushrooms(camera_x)`

Mushrooms in clusters of 3 along the bottom, under the warning. Black silhouettes with only their markings showing (where a family's forms differ). 3 of 4 clusters are this visit's family cycling through its forms; the 4th is another family.

**title.lua:38** `local dark=family_colours[family+1]`

The family's main colour, turned black.

**title.lua:41** `local beat=t()*2+cluster+place/3`

Same dance as in the forest.

**title.lua:54** `rectfill(0,title_ground,127,127,0)`

The ground line the hut walks on; the text below sits on it.

**title.lua:58** `print_all("\^w\^t itchcap|33|10|2;\^w\^t itchcap|32|9|7;harv`

All fixed title text in one print_all string (text|x|y|colour; records split by `;`): the double-size name with a purple shadow (the W is a space, drawn by draw_title_logo), the tagline, the red-on-black warning, the controls with PICO-8 button glyphs (139/145 left/right, 142 O, 151 X, 148 up), and the cabinet prompt.

**title.lua:61** `title_w="xx....xxxx....xxxx....xxxx....xxxx.xx.xxxx.xx.xxxxx`

A hand-drawn W, 8x10 (x = pixel), because PICO-8's doubled w reads as a U (user). White over a purple shadow. Then a witch hat on the first letter and a mushroom growing from the second.

**title.lua:76** `spr(21,113,107)`

A broom icon for the up button in the controls line.

**title.lua:77** `print(level_text(),9,115,10)`

The level (up/down), alternating par and best when a best exists.

**title.lua:81** `if t()%1<0.6 then print("\151 to play",44,122,7) end`

Flashing "X to play".

## victory.lua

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

## witch.lua

**witch.lua:1** `function reset_witch()`

The player. x = middle, y = feet, in world pixels. Ground is solid all the way down, so a single foot point stops her at steps; branches only catch her landing from above.

**witch.lua:2** `witch=parse_record("vx=0,vy=0,facing=1,air_frames=0,jump_buf`

Starting fields via parse_record. `poison` counts down from poison_frames (660 = 11s); `dose` = mistakes within that window.

**witch.lua:9** `w.trip=max(w.poison/poison_frames*4-1)/3`

`trip` = how strongly she feels the poison, 1 down to 0; it reaches 0 with the last quarter (2.75s) of the poison left. That tail is "wearing off" (faint ripples, wearing-off music).

**witch.lua:11** `local top_speed=run_speed/(1+w.trip*deep/4)`

Poison slows her: slightly at dose 1, to a third at dose 8.

**witch.lua:12** `w.sat=w.dose>=9 and w.poison>poison_frames-sit_frames`

At dose 9 she sits for 5s: no walking, jumping, flying or picking.
Keep: 5s, not 15 (the user called 15 a death sentence).

**witch.lua:13** `w.confused=w.trip>0 and w.dose>5 and (w.dose<9 or w.sat)`

From dose 6, while the trip lasts, mushrooms shape-shift and picks fail. After sitting out dose 9 she can identify mushrooms again.

**witch.lua:14** `local idle=w.sat or mode!="play"`

Idle (sitting, or after the run ends while she lands and rests) ignores input.

**witch.lua:15** `w.unsteady=w.confused and 1 or w.trip>0 and w.dose>2 and 0.4`

World unsteadiness for unsettled(): 0.4 from dose 3, 1 when confused.

**witch.lua:17** `if btnp(3) and not idle then`

Down: cackle ("hee hee hee!", drifting).

**witch.lua:23** `if btnp(2) and w.broom_wait==0 and not idle then`

Up: the broom carries her about a screen's width the way she faces, skimming the ground, then rests (broom_rest).

**witch.lua:24** `w.flying,w.broom_wait,w.fly_y=broom_frames,broom_rest,w.y`

Flight starts level at her current height.

**witch.lua:30** `if w.trip>0 then`

Drunk flight while tripping: no faster than her sober walk, bobbing more with dose; same direction, still clears obstacles.

**witch.lua:32** `weave=(1-cos(w.flying/20))*(3+deep*1.5)`

Two smooth swells per flight, no corner at the bottom.

**witch.lua:35** `w.fly_y=min(w.fly_y,min(ground_top(w.x),ground_top(w.x+w.fac`

Climbs only for ground in the way, looking 28px ahead, eased so she swoops over steps; never descends mid-flight.

**witch.lua:44** `w.vx*=0.8`

Friction, snapped to 0 below 0.05. Without the snap a leftward speed decays to the smallest negative number and she creeps forever.

**witch.lua:57** `if btnp(4) and not idle then w.jump_buffer=6 end`

Jump buffer (6 frames) plus coyote time: a press just before landing or just after leaving an edge counts.

**witch.lua:63** `if not btn(4) and w.vy<-1 then w.vy=-1 end`

Releasing jump early cuts it to a short hop.

**witch.lua:82** `local w,frame=witch,0`

Frames: 0 stand, 1-4 walk, 5 rise, 6 fall.

**witch.lua:88** `if w.flying>0 then`

On the broom: the falling frame, with a brown stick and yellow bristles drawn under her.

**witch.lua:96** `if w.trip>0 and w.dose>2 then`

From dose 3 while tripping: green face, and hat, dress and shadow cycling bright colours out of step.

**witch.lua:101** `spr(w.sat and 170 or 32+frame*2,w.x-8,w.y-16,2,2,w.facing<0)`

Sitting has its own sprite (170).

**witch.lua:103** `if w.sat then`

While sat: little mushrooms orbit her head, one per family, each cycling through its family's forms.
