# blocks.lua

**blocks.lua:1** `function cell_of(x,y,z)`
The key of a cell in the grids the breath and blocks share: 1 m across, 2.2 m high layers (layer 0 is where soldiers stand), key x+z*64+layer*4096 for a 50 m plane. `heat_at` is the breath's (breath.lua); `block_at` the standing blocks', rebuilt each frame, which stops puffs at walls.

**blocks.lua:9** `function reset_blocks()`
Buildings are boxes in data.lua's `buildings`, each "u:v:y:w:d:h" in the building's own axes, turned by its `turn` so two sides show. The user asked for wood and stone "so it feels like you're knocking down box towers"; this replaced the drawn cottage.

**blocks.lua:20** `function add_block(kind,x,y,z,w,d,h,turn,debris)`
A block's material is a `materials` row: colours, `mass`, hp per cubic metre, whether it `burns`, `burn_rate`, `spread`, `break_speed`, and what it breaks into (`pieces` of `piece_size`). At `max_blocks` the oldest debris goes.

**blocks.lua:39** `function wake_near(block)`
Knocking or breaking a block wakes every block within a metre of it and marks the layout changed, so `block_at` is rebuilt and only the neighbourhood checks its support. The user asked that "static objects need to wake up before updating".

**blocks.lua:46** `function shatter(block)`
Breaking: the block goes, and `pieces` pieces fly off (`chip`).

**blocks.lua:54** `function chip(block)`
One piece flying off with the block's own speed: wood a long strut, stone a rubble cube of `piece_size`; charred if the block was burning. A knock (a dash, a slam, a fall) cracks a block by `knock_damage` times how hard it was knocked, debris excepted. Stone chips one off each time its hp falls past another quarter (`quarter`, `chip` in add_block), so stone struck by the dragon crumbles into cubes (fire does not harm it); it never shows the charred faces wood does. The user asked for this ("not have the faces break").

**blocks.lua:64** `function floor_under(block)`
A block's floor is the highest top of a resting block under it (centres within 0.6 of their radii) or the ground.

**blocks.lua:75** `function update_blocks(dragon)`
A block runs its update only while awake (`block_awake` frames after waking), moving or burning. A sleeping block looks round once every `block_wake` frames, staggered by its place in the list: breath in its cell or the dragon within 5 m wakes it. `block_at` is rebuilt only when the layout changed. Awake: heat from the breath's grid in the block's cell takes hp from wood and sets it alight (fire does not harm stone); burning wood loses `burn_rate`, throws flame and lights wood it touches by `spread` a frame. A moving block falls, spins, lands on its floor and breaks if it lands harder than `break_speed`; fast, it throws soldiers it passes. An awake resting block with nothing under it starts to fall, with a little sideways drift so towers spill. The dragon's chest, head and hips against a low block: charging (faster than the swarm's `knock_speed`) knock it along the heading by `block_throw` over its mass, cost the dragon `block_drag` times the mass of its speed and an impact of the mass, and if still faster than `break_speed`, smash it; walking, the chest is pushed out and the dragon's speed and run are zeroed, or it built up running speed against the wall and knocked it over from a standstill (test_blocks caught this).
**Keep:** stone must stop the dragon harder than wood, and a dash must break wooden walls (test_blocks).

**blocks.lua:171** `function fill_face(a,b,d,colour)`
A box face is a parallelogram: filled with PICO-8's native `line`, one line along its longer edge for each pixel of its shorter one, then outlined. It replaced a Lua scanline fill that took 124% of a frame for the whole scene; drawing is now about 60% at worst (tests/probe_cpu.lua, not in the suite).

**blocks.lua:195** `function draw_block(block)`
A box: the side faces whose outward normal points at the camera, lit or shaded by which way they face, then the top. Charred below a third of their hp; burning tops flicker.
