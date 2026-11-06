# dragon.lua

**dragon.lua:1** `function new_dragon(x,z,heading)`
`dragon.x,z` is the chest, on the ground plane. `spine[1]` is the hips, `spine[2..]` the tail. Legs 1 and 2 are front, 3 and 4 back; `side` is 1 or -1; `group` pairs the diagonals (front left with back right) for a trot.

**dragon.lua:18** `function frame_of(dragon,leg)`
Front legs hang from the chest facing `heading`; back legs from the hips facing along hips to chest, so the back legs turn with the body and not the input.

**dragon.lua:35** `function update_dragon(dragon,input)`
Input is one btn() bitmask a frame and nothing here reads the clock or rnd, so a replay ends on the same spot (test_boot). The heading turns at most `turn_rate` a frame towards the stick; heading on (within about 18 degrees of the stick) builds `run` over `run_ramp` frames from `walk_max` up to `run_max`, so the walk accelerates into a run (the user asked for this); a sharp turn, breathing or letting go drops it back; speed is held down by the cosine of how far it still has to turn, so a big turn pivots in place before walking. O breathes (slower turn and walk). X tapped (let go within `dash_hold` frames, on the ground) is a pounce: `pounce_windup` frames crouched, then a leap at `pounce_lift` up and `pounce_speed` forward under `pounce_gravity` (about 2.4 m high, 0.9 s, 9.6 m: the user asked for 1.5 body lengths, "like a dog jumping hurdles"), unsteerable, the head reaching 0.6 m per metre of height and the jaws opening on the way down; landing is the slam (swarm.lua `slam`). X held is a dash: `dash_max` straight ahead, steered at `dash_turn`, wings at `dash_wings`. Above the top speed it brakes by `dash_brake` a frame, so it keeps some momentum. While the jaw is open (breathing, or falling in a pounce) the head drops by `head_drop` times it, so the breath sweeps the ground where the crowd stands and the bite snaps at soldier height. `crouch` lowers the whole body by `crouch_drop` (the head half as much again) while it dashes or winds up a pounce.
**Keep:** the user asked for X as tap and held dash, for a dragon that "feels like a lizard hunting"; wings no longer have a button.
**Keep:** `dragon.age` drives the idle bob instead of `t()`, for replays.

**dragon.lua:96** `function follow_spine(dragon)`
Each node is pulled towards the straight continuation of the segment before it (the hips towards their place behind the chest, by `hips_follow`; tail joints by `tail_stiffness`, times `tail_loosen` for each joint further out), then put back `gap` from the one before. The tail leaves the hips in line with the spine and curves more towards its tip; the body swings round behind a turn.
**Keep:** the user asked for the top joins stiff, losing stiffness as it thins; test_turn fails if the first tail joint bends as much as the tip (16 against 71 degrees in a U-turn, 105 against 55 without stiffness).

**dragon.lua:114** `function step_legs(dragon)`
In the air the feet come up with the body: the front pair reach forward by `pounce_reach` and ride 0.4 m above the body's lift; rising, the hind pair stretch back and low (pushing off), falling they tuck under; they land where they are. Planted feet never move. A diagonal pair lifts together when either foot is `step_dist` from its rest spot (`settle_dist` once stopped), and only when the other pair is planted. A step lasts `step_frames` at walking speed and less the faster it goes (at least 3 frames), so the feet keep up at a dash, and it ends `step_lead` of a step's travel ahead of the rest spot, and lifts in an arc scaled by its length. `bob` raises the body a little while feet are up.
**Keep:** test_gait counts a planted foot that moved, both pairs up at once, and a leg longer than its two bones; all must be 0.

**dragon.lua:180** `function knee_of(dragon,leg)`
Two-bone IK in 3D: the knee sits off the hip-to-foot line by what the bones have to spare, towards `bend` with the part along the line removed. Front elbows bend back, hind knees forward, both splayed out a little. Returns the hip-to-foot length as well, for the test.
