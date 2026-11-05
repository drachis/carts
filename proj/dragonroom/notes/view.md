# view.lua

**view.lua:5** `function update_view(view,dragon)`
Dustroom's camera: eases after the dragon by `camera_speed_change` and leads in the direction it faces by up to `camera_lookahead` metres at full speed. Not clamped: the plane floats in the void and its edges can show.

**view.lua:13** `function project(x,y,z)`
Three quarter projection, orthographic: x across, z towards the camera (down the screen), y up. `view_y` puts the ground under the screen's middle so the body is centred.

**view.lua:18** `function depth_of(x,y,z)`
Nearness to the camera, for the draw order: larger is drawn later.

**view.lua:22** `function draw_plane()`
The 25 m plane: sand, a lip on its near edge, a line each metre, dotted except every fifth.
