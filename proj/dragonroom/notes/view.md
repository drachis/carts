# view.lua

**view.lua:5** `function update_view(dragon)`
Dustroom's camera, kept in globals (`cam_x`, `cam_z`, `look_x`, `look_z`: a token cheaper a use than a table): eases after the dragon by `camera_speed_change` and leads in the direction it faces by up to `camera_lookahead` metres at full speed. Not clamped: the plane floats in the void and its edges can show.

**view.lua:13** `function project(x,y,z)`
Three quarter projection, orthographic: x across, z towards the camera (down the screen), y up. `view_y` puts the ground under the screen's middle so the body is centred.

**view.lua:18** `function depth_of(x,y,z)`
Nearness to the camera, for the draw order: larger is drawn later.

**view.lua:22** `function draw_plane()`
The 25 m plane: sand, a lip on its near edge, a line each metre, dotted except every fifth.

**view.lua:47** `function insert_sorted(list,thing,x,y,z)`
The scene's draw list. Things to draw go into `items` (the scene) or `parts` (the dragon's one-piece body, body.lua), each with a depth; insertion keeps them sorted, farthest first. Breath is not sorted in: it is drawn in two layers (`draw_puffs`) because sorting 160 puffs in cost more than the frame.

**view.lua:58** `function draw_items(colours)`
Each item resets the palette; the dragon's items (not `plain`) are drawn in red's ramp (2, 8, 14, 9), which the draw palette swaps for the chosen colour: the engine's own way to recolour pixel art, and it will recolour sprite parts drawn later too.
**Keep:** 10 (eyes), 0, 4 and 15 are not swapped.
Kept out of body.lua so test carts that never look at the dragon can leave body.lua out (tests/no_body.lua stands in for `add_dragon`).
**Keep:** nothing outside body.lua may call into it but `add_dragon`, or those carts break.
