# main.lua

**main.lua:1** `spawn_x,spawn_y=16,105`
The hero's start: on the floor (whose top is y 112) at the room's left.

**main.lua:3** `hero_sprites=parse_record[[`
The hero's pose sprite by state; wall_slide and wall_run share one.

**main.lua:17** `function _update60()`
One input from replay.lua, then the hero, then the camera: the order replays depend on.

**main.lua:22** `function _draw()`
The map under the camera, the hero flipped by facing, then the HUD over a black box (it sits on the ceiling's bricks, where text alone was unreadable): mode and frame (red in a replay), then state and speeds for tuning.
