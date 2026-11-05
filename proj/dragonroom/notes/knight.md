# knight.lua

**knight.lua:1** `function knight_door()`
He comes out of the cottage's door, or from a corner of the plane once it has fallen. `knight` in data.lua is his spec; `foe` his state.

**knight.lua:23** `function wound_knight(kind)`
What a breath does to him is data: `wounds` hp per puff (a fifth of it while he guards), `chill` frames at `chill_slow` speed (frost). A puff hits him once, within 2.2 m up and 0.7 m across plus half its own speed, so a fast lightning streak cannot jump over him between frames (breath.lua).

**knight.lua:36** `function crush_knight(leg)`
A foot landing within `crush` of him kills him (dragon.lua `step_legs`). Up close, stamping is the answer: the mouth is 3.4 m ahead of the chest, so a knight at the front foot is behind the breath.

**knight.lua:40** `function update_knight(dragon)`
Wyrmfire's legend rhythm on a `cycle`-frame clock: walk to the dragon's nearest foot and stop at `reach`, striking every `strike_every`; from `guard_at` raise the shield; from `gather_at` flash white and back off; from `lunge_at` dash in for one triple blow. Nothing here uses rnd.
**Keep:** test_knight places him by hand and holds his clock to test each breath; a change to the rhythm's timing needs its numbers checked there.

**knight.lua:83** `function hurt_dragon(dragon,amount)`
The dragon's health; it flashes white for a few frames (body.lua) and at 0 main.lua shows "the knight wins" and restarts.

**knight.lua:89** `function add_knight()`
Drawn small from lines and circles in screen space at points round his feet: legs swinging with his walk, tabard body (the colour row's `foe`, which contrasts with the dragon), helmet and plume, sword swinging on a blow, shield drawn in front of him or behind by which side faces the camera. Dead, he lies flat until he respawns.
