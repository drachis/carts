# breath.lua

**breath.lua:5** `function update_breath(dragon,breath)`
While O is held and the jaw is open, `rate` puffs a frame leave the mouth in a cone of `spread` turns, carrying the dragon's speed. Only gravity changes height; drag slows them across the ground. A puff reaching the ground stops falling, and its first landing may leave a mark (always, if it `sticks`, and then it ends). The breath's sound is retriggered every `breath_sound_every` frames.

**breath.lua:51** `function draw_puffs(breath,near)`
Puffs nearer the camera than the chest are drawn after the dragon, the rest before it. Lightning puffs are a jagged line from where they were 1.5 frames ago; poison is dithered thinner as it ages.
