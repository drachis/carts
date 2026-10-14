# main.lua notes

Notes on main.lua, one per heading: the quoted code, short facts, and a **Keep:** line where a change must respect something. Format and upkeep: ../CODE_NOTES.md.

**main.lua:1** `cartdata("witchcap_1")`

The game loop, screens and HUD. `mode`: "title", "play", "brewed" (delivered in time) or "cold" (time ran out). 9 levels; brewing `level` unlocks the next, up to `unlocked`. Cartdata: 1 = unlocked; 10+level = best time in frames (0 = never brewed); 31-39 = potions found per colour; 41-49 = found lively.
Keep: the cartdata layout; players' saves depend on it.

**main.lua:9** `function start_run(from)`

`from` is the mode the run starts from (nil = from scratch). `intro` counts frames since arriving from the title, when the level ripples into shape (unsettled).

**main.lua:14** `local shift=witch.x-was+(from=="title" and title_view-64 or `

The hut is not reset. It shifts by the witch's move, so it keeps its screen place and mid-step pose (title view offset title_view, game view 64) instead of striding in.
Keep: on level 1 the hut starts where it stood on the title (user; checked in tests/test_title.lua).

**main.lua:19** `foot.to_x=(foot.to_x or 0)+shift`

Shifts a swinging foot's landing spot too.

**main.lua:21** `for puff in all(hut.smoke) do puff.x+=shift end`

Shifts its smoke too, and resets where it last saw her.

**main.lua:32** `function play_music(pattern)`

Starts a music pattern only if it is not already playing, so callers can request one every frame. Music keeps channels 0-2; channel 3 is left for sound effects. Patterns (gen_cart.py MUSIC): 0 forest tune; 4 title lullaby; 6 brew fanfare, continuing into the 7 glow loop; 8 cold dirge; 9, 11, 13 trip stages 1-3; 15 sit; 16 wearing off.
Keep: patterns use only 3 channels. tests/test_boot.lua checks which pattern each screen and trip stage plays.

**main.lua:41** `function choose_level()`

Up/down choose among unlocked levels on the title and after a cold pot. Left/right are for moving, so not used here.

**main.lua:45** `function level_text()`

"level N", with PICO-8's down arrow (131) when lower is possible, up arrow (148) when higher, and a star (146) when all its potions are found.

**main.lua:80** `play_music(witch.poison<1 and 0 or witch.sat and 15 or witch`

Music follows the trip: no poison = forest tune; sitting = sit; trip over but poison remaining = wearing off; else stage by dose: 1-2 stage 1, 3-5 stage 2, 6+ stage 3.

**main.lua:86** `elseif frames_left==0 and #flights==0 then`

Time up only when no delivered mushroom is still in flight.
Keep: a delivery started at or before 60s still completes the level (user).

**main.lua:96** `if mode_frames>(mode=="brewed" and again_frame or 30) then`

Buttons are ignored until the end screen has been visible a moment.

**main.lua:98** `if mode=="brewed" then level=min(level+1,unlocked) end`

After a brew: X next level, O replay the same level, down to the title.

**main.lua:111** `return flr(frames/6)/10 .."\147"`

Times show with PICO-8's hourglass glyph (147) as the seconds sign.

**main.lua:125** `function draw_hud()`

The status bar along the bottom over the earth: recipe, pot direction, level, broom, clock. The sky stays clear for the hut and moon.

**main.lua:130** `if slot.state>0 then`

Recipe slot colours: yellow in the basket, green in the pot.

**main.lua:134** `local away=near(cauldron_x)-witch.x`

Pot direction: a small cauldron in a green glow, with an arrow on the side the pot lies.

**main.lua:144** `print("l"..level,83,121,6)`

The level, between the pot and the broom.

**main.lua:145** `local rested=1-witch.broom_wait/broom_rest`

Broom icon with a recharge bar under it, grey while resting.

**main.lua:167** `draw_banner("the pot went cold",8,5,"\151 try again "..level`

Cold screen via draw_banner (shared with the victory screen): X retries; up/down choose another unlocked level. Shows how many were delivered.

**main.lua:179** `draw_backdrop(camera_x,frames_left/60/level_seconds)`

Draw order, back to front: stars, moon, trees, far bats; the hut; the world; the trip; mushrooms and witch; effects and words; the leaves and near bats; the HUD.

**main.lua:180** `if mode=="brewed" then silhouette() end`

After a brew the world is a silhouette (effects.lua silhouette: colours 1-15 to black except 7, 9, 10), so only windows, lantern and potion glow show. It is reapplied after draw_trip, which resets the palette.

**main.lua:182** `local view_x,view_y=camera_x+rnd(shake/4)-shake/8,rnd(shake/`

The world is drawn view_drop px down, leaving room to shake.

**main.lua:186** `draw_trip()`

Trip ripples over sky, hut and ground, behind mushrooms and witch.
Keep: this layer order (user request).

**main.lua:193** `if message_frames>0 then`

Speech above the witch, in world space.

**main.lua:198** `x,y=message_x+age*0.35+sin(age/50+letter/7)*2,`

Drifting speech ("hee hee hee"): released where said, each letter rising and drifting right like smoke, slightly out of step with the one before.
