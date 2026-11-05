# main.lua

**main.lua:12** `function start_play(next_mode)`
Every run starts the dragon at the plane's centre facing three quarters to the camera; the press that started it is held back (`menu_held`) until it is let go, so the O that leaves the picker does not breathe. Recording starts here (dustroom's replay).

**main.lua:23** `function next_input()`
In a replay, any fresh press ends it and starts a new run. Input is recorded after the held-back mask, so a replay needs no starting mask.

**main.lua:38** `function update_pick()`
The picker: the dragon turns slowly in place (its feet settle by IK as it turns), left and right change colour, opening the wings and breathing for a moment to show it; O or X begins.
