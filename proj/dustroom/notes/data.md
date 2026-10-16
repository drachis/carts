# data.lua

**data.lua:1** `function parse_record(text,separator,into)`
`name=value` lines into a table, or straight into globals with `_ENV`; numbers convert (split's default).

**data.lua:10** `parse_record([[`
Every tuning value, as globals, in pixels and frames at 60fps. Names follow Dustforce's own movement and camera fields wherever one matches (from its scripting API, Dustscript: dustapi.readthedocs.io, class controllable, dustman and camera): run_max, run_start, run_accel, idle_fric, skid_fric, fall_accel, fall_max, hover_accel, jump_a, dash_speed, dash_max, wall_slide_speed, wall_run_length, roof_run_length; camera_speed_change after the camera's speed_change, camera_lookahead after set_lookahead. The values are this cart's own first tuning, not Dustforce's: its numbers are in compiled bytecode nobody has read yet, and its units differ (pixels per second, 48px tiles).
Names without a Dustforce field: light_* and heavy_* (the attacks' frames, reach and height, and heavy_hold, the frames X is held for a heavy one; Dustforce has light_intent and heavy_intent), heavy_fall_accel and heavy_fall_max (Dustforce has fall_intent and heavy_fall_threshold, not these), air_accel, jump_buffer, coyote_frames, dash_frames, wall_run_speed, wall_jump_x, hero_w, hero_h, room sizes, camera_lookahead_speed, replay_max (two minutes of input at 60fps), and the snd_ numbers: the order of SOUNDS in gen_cart.py, which writes them.
Keep: the Dustforce names, so measured values can replace these one for one.
