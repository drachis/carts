# swarm.lua

**swarm.lua:1** `function reset_swarm()`
The swarm is `swarm_count` soldiers that are never removed: a dead one waits `corpse_frames` and is spawned again `swarm_spawn` metres from the dragon in a random direction (just off screen), kept on the plane. Its tuning is the `swarm_` globals in data.lua's record (one token cheaper a use than a `swarm` table's fields). The user asked for "dynasty warriors style with swarms of enemies that go flying as the dragon charges them or crowds that burn and scream"; this replaced the single knight.

**swarm.lua:10** `function spawn_soldier(soldier)`
States: "march" (to the dragon and fighting), "burning", "dead", and nil, which is flying. A soldier is spawned with every field the draw reads.
**Keep:** a soldier can be drawn before its first update (a restart from the menu); test_boot draws straight after a restart.

**swarm.lua:17** `function throw_soldier(soldier,vx,vz)`
Thrown: the push it was given, plus a lift that grows with it, and a tumble.

**swarm.lua:28** `function crush_swarm(leg)`
A landing foot within `crush` fells a soldier and is an impact (main.lua `impact`).

**swarm.lua:43** `function slam(dragon)`
The pounce's landing: an impact of `slam_impact`, the dragon keeping `slam_stop` of its speed, a ring of dust (the `dust` kind) thrown out at `slam_dust`, and a soldier under the chest crushed flat. Then a shockwave (`shock`, drawn in main.lua as a ground ring) runs out from the body's edge at `shock_speed` to `slam_radius`; each frame it throws the soldiers and jolts the low blocks between its last radius and its new one, so they go in order of distance, harder the nearer (`slam_throw`), and wood near the landing breaks. The user asked that "landing should send out a shockwave". While airborne, charging contact is off in swarm.lua and blocks.lua: it is the landing that hits.

**swarm.lua:77** `function update_swarm(dragon)`
Flying soldiers fall under `gravity` with `air_drag`, and knock down any standing soldier within `bump` with 0.7 of their speed: bodies thrown into a crowd throw it. On the ground they are dead. Standing soldiers read `heat_at`, the 1 m grid of breath built in breath.lua, instead of every puff: heat takes hp (not from the burning), `chill` slows, and a breath that `ignites` sets them "burning", running in circles and screaming for `burn_frames` before they fall charred. Each soldier thinks only once every `think` frames, staggered by his slot: then he picks where to go and turns to the dragon, and in between he keeps walking the step he chose (the user: "spread actions across frames ... continue its previous action"). Only a burning soldier runs the burning logic, and only a standing one reads the heat. The dragon's body is checked only for soldiers within 6 m of its chest. Marching, each makes for its own place on a ring round the dragon (`ring`, 0.8 to 1.3 times it per soldier, turning slowly), so they mob it rather than pile up. Touching the chest, head or hips: if the dragon is faster than `knock_speed` (a dash, not a walk or a pounce in the air) the soldier is thrown along its heading by `throw` times its speed and outwards by `scatter`, the dragon loses `drag` of its speed and there is an impact; otherwise he is shoved to the edge of the body and strikes every `strike_every` frames of contact for `damage`.
**Keep:** nothing here may change the dragon's motion except through `dragon.speed` and impacts, which are deterministic: replays stay exact (test_boot).

**swarm.lua:165** `function draw_soldier(soldier)`
Sprites from gen_cart.py, which the user asked for over drawn figures ("sprites over IK creatures would read better"): 64 and 65 walking, 66 thrusting the spear, 67 burning with arms up, each 8x16 side on and flipped to face left; 68 to 74 the walk turned by quarter turns in 16x16 cells for tumbling (by its spin); The corpse shows what killed him, as the user asked ("different death sprites depending on the element"): the breath's `corpse` column (96 charred, 98 a lightning skeleton, 100 poisoned, 102 frozen standing in ice, 104 an acid puddle), `crush_corpse` (106, flattened) under a foot, and 70 (lying) when thrown; all 16x16 with the ground on row 11. The tabard and shield are 12, swapped for the colour row's `foe` (flickering 8 to 10 while burning). Outlines are 1, since 0 is transparent.
**Keep:** sprite numbers here and in gen_cart.py's SPRITES go together.
