# witch.lua notes

Notes on witch.lua, one per heading: the quoted code, short facts, and a **Keep:** line where a change must respect something. Format and upkeep: ../CODE_NOTES.md.

**witch.lua:1** `function reset_witch()`

The player. x = middle, y = feet, in world pixels. Ground is solid all the way down, so a single foot point stops her at steps; branches only catch her landing from above.

**witch.lua:2** `witch=parse_record("vx=0,vy=0,facing=1,air_frames=0,jump_buf`

Starting fields via parse_record. `poison` counts down from poison_frames (660 = 11s); `dose` = mistakes within that window.

**witch.lua:9** `w.trip=max(w.poison/poison_frames*4-1)/3`

`trip` = how strongly she feels the poison, 1 down to 0; it reaches 0 with the last quarter (2.75s) of the poison left. That tail is "wearing off" (faint ripples, wearing-off music).

**witch.lua:11** `local top_speed=run_speed/(1+w.trip*deep/4)`

Poison slows her: slightly at dose 1, to a third at dose 8.

**witch.lua:12** `w.sat=w.dose>=9 and w.poison>poison_frames-sit_frames`

At dose 9 she sits for 5s: no walking, jumping, flying or picking.
Keep: 5s, not 15 (the user called 15 a death sentence).

**witch.lua:13** `w.confused=w.trip>0 and w.dose>5 and (w.dose<9 or w.sat)`

From dose 6, while the trip lasts, mushrooms shape-shift and picks fail. After sitting out dose 9 she can identify mushrooms again.

**witch.lua:14** `local idle=w.sat or mode!="play"`

Idle (sitting, or after the run ends while she lands and rests) ignores input.

**witch.lua:15** `w.unsteady=w.confused and 1 or w.trip>0 and w.dose>2 and 0.4`

World unsteadiness for unsettled(): 0.4 from dose 3, 1 when confused.

**witch.lua:17** `if btnp(3) and not idle then`

Down: cackle ("hee hee hee!", drifting).

**witch.lua:23** `if btnp(2) and w.broom_wait==0 and not idle then`

Up: the broom carries her about a screen's width the way she faces, skimming the ground, then rests (broom_rest).

**witch.lua:24** `w.flying,w.broom_wait,w.fly_y=broom_frames,broom_rest,w.y`

Flight starts level at her current height.

**witch.lua:30** `if w.trip>0 then`

Drunk flight while tripping: no faster than her sober walk, bobbing more with dose; same direction, still clears obstacles.

**witch.lua:32** `weave=(1-cos(w.flying/20))*(3+deep*1.5)`

Two smooth swells per flight, no corner at the bottom.

**witch.lua:35** `w.fly_y=min(w.fly_y,min(ground_top(w.x),ground_top(w.x+w.fac`

Climbs only for ground in the way, looking 28px ahead, eased so she swoops over steps; never descends mid-flight.

**witch.lua:44** `w.vx*=0.8`

Friction, snapped to 0 below 0.05. Without the snap a leftward speed decays to the smallest negative number and she creeps forever.

**witch.lua:57** `if btnp(4) and not idle then w.jump_buffer=6 end`

Jump buffer (6 frames) plus coyote time: a press just before landing or just after leaving an edge counts.

**witch.lua:63** `if not btn(4) and w.vy<-1 then w.vy=-1 end`

Releasing jump early cuts it to a short hop.

**witch.lua:82** `local w,frame=witch,0`

Frames: 0 stand, 1-4 walk, 5 rise, 6 fall.

**witch.lua:88** `if w.flying>0 then`

On the broom: the falling frame, with a brown stick and yellow bristles drawn under her.

**witch.lua:96** `if w.trip>0 and w.dose>2 then`

From dose 3 while tripping: green face, and hat, dress and shadow cycling bright colours out of step.

**witch.lua:101** `spr(w.sat and 170 or 32+frame*2,w.x-8,w.y-16,2,2,w.facing<0)`

Sitting has its own sprite (170).

**witch.lua:103** `if w.sat then`

While sat: little mushrooms orbit her head, one per family, each cycling through its family's forms.
