# data.lua

**data.lua:28** `parse_record([[`
All tuning is one record parsed into globals. Distances are metres, speeds metres a frame at 30fps (halve them to compare with the first 60fps build), angles PICO-8 turns. `pixels_per_metre`, `depth_squash` and `height_squash` are the camera: 0.6 and 0.8 are sin and cos of one tilt, so a sphere stays a circle on screen.
**Keep:** `head_y+head_r` is 5: the user asked for a 5 m dragon; test_gait fails if the standing height drifts more than 0.15 from 5.

**data.lua:157** `dragon_colours=parse_table[[`
One row a colour: the four ramp colours that replace 2, 8, 14 and 9 when the dragon is drawn (`draw_items`), and the breath it has. Black's dark is 0, the outline colour of nothing else.
**Keep:** a colour never shares its main with its own breath's colours or the sand (15) and grid (4); green was darkened to 3 because poison is 11.

**data.lua:166** `breaths=parse_table[[`
One row a breath, all numbers so a blank never shifts a column. `dip` is how steeply it leaves the mouth, `gravity` pulls height only (negative rises), `drag` slows it across the ground, `sticks` ends a puff where it lands, `streak` draws it as a jagged line, `cloud` dithers it, `mark` is the colour it leaves on the ground (0 none), `sound` its sfx. `harms`, `ignites`, `douses` and `melts` are what a puff does to blocks (blocks.lua); `above` draws it over everything. `corpse` is the sprite a soldier it kills leaves (swarm.lua); `heat` is how much a frame of it heats the dragon (lightning hottest, frost coolest). `flame` and `smoke` are burning wood's, not a dragon's: no colour names them.

**data.lua:195** `wing_folded=split"-0.5,0.35,1.3,-2.6,0.45,0.9,-2.3,0.4,0.4,-`
Wing shape as triples (ahead, out, up) in metres from the shoulder: wrist, three finger tips, then where the membrane joins the body. `add_wing` blends folded to open by `dragon.wings`.
