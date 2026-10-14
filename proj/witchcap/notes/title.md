# title.lua notes

Notes on title.lua, one per heading: the quoted code, short facts, and a **Keep:** line where a change must respect something. Format and upkeep: ../CODE_NOTES.md.

**title.lua:1** `function reset_title()`

Title screen, built of independent pieces that draw_title calls back to front. The scene is the game's own hut walking forever after a point moving right (`witch` is only that point), with the swamp scrolling past. Also counts stars and starts the lullaby.
Keep: tests/stub_title.lua stands in for this module in carts that do not need it.

**title.lua:6** `local start=witch.x-title_pace*hut_keenness`

Places the hut where it would be had it always been walking.

**title.lua:10** `title_family=flr(rnd(7))`

The mushroom family shown along the bottom this visit.

**title.lua:11** `for frame=1,120 do update_title() end`

2s of walking before the first frame, so it opens mid-stride.
Keep: the hut must not step-together on the title (tests/test_title.lua checks each landing passes the other foot).

**title.lua:17** `if btnp(4) then cabinet_open=not cabinet_open end`

O toggles the potion cabinet. Inside: up/down page a screen of shelves, left/right change level.

**title.lua:22** `local far=cabinet_open and 2.4 or 1`

cabinet_door: 0 open, 1 shut, and beyond 1 while shut and switching levels: still to 1.72 (0.2s), sliding to the next cabinet until 2.34, page turns at 2.4 (door back to 1, then opening).
Keep: doors close fully, pause, slide, then open (user).

**title.lua:27** `function draw_title_hut(camera_x)`

The hut as a black silhouette; only window and lantern yellows and oranges and bone white show.

**title.lua:34** `function draw_title_mushrooms(camera_x)`

Mushrooms in clusters of 3 along the bottom, under the warning. Black silhouettes with only their markings showing (where a family's forms differ). 3 of 4 clusters are this visit's family cycling through its forms; the 4th is another family.

**title.lua:38** `local dark=family_colours[family+1]`

The family's main colour, turned black.

**title.lua:41** `local beat=t()*2+cluster+place/3`

Same dance as in the forest.

**title.lua:54** `rectfill(0,title_ground,127,127,0)`

The ground line the hut walks on; the text below sits on it.

**title.lua:58** `print_all("\^w\^t itchcap|33|10|2;\^w\^t itchcap|32|9|7;harv`

All fixed title text in one print_all string (text|x|y|colour; records split by `;`): the double-size name with a purple shadow (the W is a space, drawn by draw_title_logo), the tagline, the red-on-black warning, the controls with PICO-8 button glyphs (139/145 left/right, 142 O, 151 X, 148 up), and the cabinet prompt.

**title.lua:61** `title_w="xx....xxxx....xxxx....xxxx....xxxx.xx.xxxx.xx.xxxxx`

A hand-drawn W, 8x10 (x = pixel), because PICO-8's doubled w reads as a U (user). White over a purple shadow. Then a witch hat on the first letter and a mushroom growing from the second.

**title.lua:76** `spr(21,113,107)`

A broom icon for the up button in the controls line.

**title.lua:77** `print(level_text(),9,115,10)`

The level (up/down), alternating par and best when a best exists.

**title.lua:81** `if t()%1<0.6 then print("\151 to play",44,122,7) end`

Flashing "X to play".
