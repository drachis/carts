# hero.lua

The hero's movement, on Dustforce's structure (run with a start speed and skid, jump with a held-jump hover, heavy fall, roof run, air dash charges, wall slide, wall run, wall jump), with this cart's own values (notes/data.md). Every update takes one input bitmask, btn()'s: 1 left, 2 right, 4 up, 8 down, 16 O, 32 X. O is both jump and dash (the user: "dash and jump should share a button"), leaving X for attacks: O on the ground, in coyote time or against a wall jumps; down+O on the ground and O in mid-air dash (the air dash spends a charge); O in the air with no charge left is buffered as a jump for the landing. Live play and replay both feed it, so a replay is exact.

**hero.lua:1** `function new_hero(x,y)`
x, y are the top left of a hero_w x hero_h box (6x7), drawn as an 8x8 sprite at x-1, y-1. held is last frame's input, so a press is a bit set now and not then; start_room sets it to what was held when the room started (a press that belongs to the pause menu is not a jump).

**hero.lua:5** `function slide(hero,dx,dy)`
Moves along one axis at most a pixel at a time and stops at the first solid. When blocked it snaps that axis down to the whole pixel (flr, in every direction: collision covers the pixels from the position rounded down, so flr is flush on all four sides; ceil had left a pixel's gap going left or up, and a roof run never touched the ceiling), so the hero rests flush, never at a fraction.
Keep: tests/test_moves.lua checks a jump lands back at exactly spawn_y.

**hero.lua:23** `function update_hero(hero,input)`
Order each frame: contacts (ground, wall side, ceiling), resets on the ground (coyote, dash charges, wall and roof run frames, y snapped), whether O dashes, the jump buffer (an O that dashed is not also a jump), a dash start, then either the dash (no gravity, speed held) or the run/air speed, the wall run or gravity, and the jump (ground or coyote first, else a wall jump), then the move.
Running on the ground: speed starts at run_start, grows by run_accel to run_max; above run_max (after a dash) it falls back by idle_fric; reversing adds skid_fric against the motion; no input brakes by idle_fric. In the air input only steers up to run_max.
Gravity is hover_accel while jump is held and rising (so holding goes higher: 47px against a tap's 24), else fall_accel, capped at fall_max, or wall_slide_speed while pressing into a wall. Holding down in the air (not into a wall) is a heavy fall: heavy_fall_accel up to heavy_fall_max (from y 20 to the floor: 16 frames against 23). None on the ground.
Holding up in the air against a ceiling is a roof run (Dustforce's roof_run_length): the hero clings (no gravity) and runs along it with the ground's run rules for roof_run_length frames, until up is let go or the time runs out; the ground resets it. A wall run happens moving up while pressing into a wall in the air, at wall_run_speed for wall_run_length frames until the ground resets it. A jump on a wall pushes away at wall_jump_x and turns the hero.
Sounds: snd_land on the frame the ground comes back after the air state, snd_dash as a dash starts, snd_jump and snd_wall_jump with their jumps (none of these change the motion, so replays are unaffected).
state names the pose for drawing and tests: ground, run, air, dash, wall_slide, wall_run, roof_run (drawn as run, upside down).
Keep: O's split between jump and dash (the user's call); tests/test_moves.lua checks O jumps on the ground and dashes in the air. tests/test_moves.lua measures each move; its "measure" lines are the numbers to compare when retuning.
