# building.lua

**building.lua:1** `function reset_building()`
One cottage; its spec and its state share the `building` record from data.lua. `hp` falls under breath and while it burns; at 0 it `fallen`s over `fall_frames`.

**building.lua:9** `function to_building(x,z)`
The cottage has its own axes, turned by `turn`: u along its width, v along its depth, both centred on it. Turned so two walls show: the camera has no yaw, so an unturned box shows its sides edge on.

**building.lua:20** `function building_heights()`
As it falls the walls sink to `ruin_wall` and the roof sinks into them.

**building.lua:33** `function push_out_of_building(dragon)`
While it stands the dragon's chest is pushed out of its footprint grown by `building_pad`, along the shorter way out. Its ruin can be walked over.

**building.lua:41** `function harm_building(kind)`
Data decides what each breath does: `harms` takes hp per puff, `ignites` sets it burning (fire, lightning), `douses` puts it out (frost). Poison harms nothing built.

**building.lua:48** `function update_building()`
Burning, it loses `burn_rate` a frame and throws flame from its roof; burning or ruined, it smokes. The fire burns it down on its own about eight seconds after a short breath (test_building).

**building.lua:67** `function fill_polygon(points,colour)`
Fills a convex polygon of screen points by scanlines, then outlines it in black.

**building.lua:87** `function building_face(corners,colour,normal_u,normal_y,norm`
A face is drawn only if its outward normal (in the cottage's axes) points towards the camera, which for a box with a roof is enough without sorting. Returns true when drawn, so windows and the door go only on a wall that shows.

**building.lua:97** `function add_building()`
Walls, then gables (a side wall with its peak), then roof slopes. Plaster 6 and shade 13 with a brown thatch; below a third of its hp it chars to 5 and 0. Windows glow and flicker while it burns. An ash floor once it starts to fall. Drawn unrecoloured (`plain`).
**Keep:** sand 15 and grid 4 are the ground's; the thatch shares 4 but is never on the ground.
