# hut.lua notes

Notes on hut.lua, one per heading: the quoted code, short facts, and a **Keep:** line where a change must respect something. Format and upkeep: ../CODE_NOTES.md.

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
