# filth.lua

Dust and leaves on the room's surfaces, which the hero cleans by touching them (the user asked for "dust / leaves on surfaces", after Dustforce, where cleaning dust is the point; my reading of Dustforce is that moving over dust cleans it, unchecked). One byte a room tile, kept in map memory at the room's row plus 16 (rows 16..31, which the map draw never shows and which do not overlap the sprite sheet: that starts at row 32): bit 1 top, 2 bottom, 4 left, 8 right face, 16 leaves rather than dust. gen_cart.py stamps it from FILTH: dust on every exposed face, leaves on top faces only.

**filth.lua:1** `function reset_filth()`
reload copies the filth rows back from the cart (map memory 0x2000, row 16 at +0x800, 16 rows of 128 bytes), so every start of the room, and every replay, begins with the same filth; then counts the dirty faces into filth_left.
Keep: replays depend on it; tests/test_boot.lua checks a replay starts with all of it back and ends with as much left as the live run.

**filth.lua:11** `function touch(x,y,face)`
Cleans one face of the tile under pixel x,y if it is dirty (the tile's flag 0, not solid_at: a slope's top face strip starts on pixels above its diagonal), throws five puffs (fixed spreads, not rnd, so nothing random runs in an update), and plays snd_dust or snd_leaves.

**filth.lua:22** `function clean_around(hero)`
Every pixel just outside the hero's box: below it cleans top faces, above it bottom faces, left of it right faces, right of it left faces. So standing, running, sliding and wall running all clean what they touch.

**filth.lua:34** `function clean_box(x0,y0,x1,y1)`
Cleans every dirty face whose 2px strip (the same rectangles draw_filth paints, filth_faces) overlaps the box: what an attack has to touch is exactly what is drawn.

**filth.lua:45** `function update_puffs()`
Dust puffs drift up and settle; leaves sway as they fall.

**filth.lua:55** `function draw_filth(view)`
Only the tiles in view. A 2px strip along each dirty face: dust in colour 13 with a white fleck on top faces, leaves as an orange and brown checker (fillp 0x5a5a with the two-colour 0x49). Neither colour is the hero's (12, 15, 8). On a slope tile (which carries only a top face) the strip is two lines along its diagonal instead.
