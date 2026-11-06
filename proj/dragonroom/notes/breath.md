# breath.lua

**breath.lua:14** `function add_puff(kind,x,y,z,vx,vy,vz)`
Every puff carries its `kind`, a row of `breaths`, so the dragon's breath and burning wood's flame and smoke share one list, one update and one draw. The list is capped at `max_puffs`, oldest first.

**breath.lua:19** `function update_breath(dragon,breath)`
While O is held and the jaw is open, `rate` puffs a frame leave the mouth in a cone of `spread` turns, carrying the dragon's speed. Only gravity changes height; drag slows them across the ground (`fly`, which flying soldiers and moving blocks share). A puff reaching the ground stops falling, and its first landing may leave a mark (always, if it `sticks`, and then it ends). Every puff that wounds adds its `wounds` to `heat_at`, a grid of 1 m cells in 2.2 m layers (`cell_of`, blocks.lua) rebuilt each frame, which soldiers and blocks read; a lightning streak also heats the cell half a frame behind it, or it jumps over cells. A puff's first touch of a standing block (`block_at`) bounces it back off the wall; what the breath does to blocks is in blocks.lua. The breath's sound is retriggered every `breath_sound_every` frames.

**breath.lua:73** `function draw_puffs(near)`
Puffs nearer the camera than the chest are drawn after the dragon, the rest before it; kinds marked `above` (flame and smoke, which rise off burning wood) are always drawn last, or the roof hid them. Lightning puffs are a jagged line from where they were 0.75 frames ago; clouds are dithered thinner as they age.
