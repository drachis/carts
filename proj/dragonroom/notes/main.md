# main.lua

**main.lua:12** `function start_play(next_mode)`
Every run starts the dragon at the plane's centre facing three quarters to the camera; the press that started it is held back (`menu_held`) until it is let go, so the O that leaves the picker does not breathe. Recording starts here (dustroom's replay).

**main.lua:24** `function next_input()`
In a replay, any fresh press ends it and starts a new run. Input is recorded after the held-back mask, so a replay needs no starting mask.

**main.lua:39** `function update_pick()`
The picker: the dragon turns slowly in place (its feet settle by IK as it turns), left and right change colour, opening the wings and breathing for a moment to show it; O or X begins.

**main.lua:67** `function impact(amount)`
An impact freezes the game for `impact_stop` frames per unit of strength (at most `impact_max`) and shakes the view side to side by `impact_shake` pixels, decaying by `shake_decay` a frame. Frozen frames read no input, so a replay with impacts runs longer than its count of inputs. The shake reads the clock, in drawing only. Side to side because shaking up and down shows the void under the plane (pico8-facts).
**Keep:** the user asked for physicality "like a car crashing into things".
