# camera.lua

On Dustforce's camera fields (Dustscript class camera): it eases toward its target each frame (speed_change), looks ahead of the hero's motion (lookahead), and here never shows past the room's edges.

**camera.lua:1** `function new_camera(hero)`
Starts already on its target, so a restart does not pan in.

**camera.lua:7** `function focus_x(hero,view)`
The hero's centre on screen centre, shifted by the lookahead, clamped to 0..room_w-128.

**camera.lua:11** `function update_camera(view,hero)`
The lookahead eases (camera_lookahead_speed) toward camera_lookahead in the direction of travel, scaled by speed up to run_max, and back to 0 below a tenth of it; the view eases toward the focus by camera_speed_change. y follows the hero clamped to the room, which is one screen tall, so it stays 0.
Keep: tests/test_moves.lua checks the view settles at 0 and room_w-128 at the room's ends.
