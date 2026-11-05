# breath.lua

**breath.lua:5** `function add_puff(kind,x,y,z,vx,vy,vz)`
Every puff carries its `kind`, a row of `breaths`, so the dragon's breath and the cottage's flame and smoke share one list, one update and one draw. The list is capped at `max_puffs`, oldest first.

**breath.lua:10** `function update_breath(dragon,breath)`
While O is held and the jaw is open, `rate` puffs a frame leave the mouth in a cone of `spread` turns, carrying the dragon's speed. Only gravity changes height; drag slows them across the ground. A puff reaching the ground stops falling, and its first landing may leave a mark (always, if it `sticks`, and then it ends). Every puff that wounds and is below 2.2 m adds its `wounds` to `heat_at`, a grid of 1 m cells (key x+z*32) rebuilt each frame, which soldiers read; a lightning streak also heats the cell half a frame behind it, or it jumps over cells. A puff's first touch of the building harms it by its kind's `harms` (and lights or douses it) and bounces it back off the wall. The breath's sound is retriggered every `breath_sound_every` frames.

**breath.lua:70** `function draw_puffs(near)`
Puffs nearer the camera than the chest are drawn after the dragon, the rest before it; kinds marked `above` (the cottage's flame and smoke, which rise off the roof) are always drawn last, or the roof hid them. Lightning puffs are a jagged line from where they were 0.75 frames ago; clouds are dithered thinner as they age.
