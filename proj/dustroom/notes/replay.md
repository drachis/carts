# replay.lua

Replay records the input, not positions: the run is deterministic (no rnd, fixed steps), so feeding the same inputs from the same start replays it exactly. Dustforce's replays work the same way (frames of input per entity).

**replay.lua:1** `function start_room(next_mode)`
A new hero at the spawn, a camera on it, and the filth reset. play starts a new recording; replay keeps the last one. menu_held is what was held as the room started: the press that chose a pause-menu item belongs to the menu (the user's call: "this input should be caught by the menu"), so it is neither a jump nor an interruption. The recording keeps the held state it started with, and a replay's hero starts with the same, or the replay would differ by a jump.
Keep: tests/test_boot.lua starts its replay with O held and fails if that interrupts it; tests/test_moves.lua fails if O held at a restart jumps.

**replay.lua:10** `function next_input()`
One input a frame. play: the live buttons, appended to the recording up to replay_max frames. replay: the recorded input for this frame; a fresh press (a button down that was not held when the replay began) or the recording's end goes back to play with a new recording. menu_held loses each button once it is released.

**replay.lua:22** `function setup_menu()`
PICO-8's own pause menu (menuitem): "replay run" and "restart room".
