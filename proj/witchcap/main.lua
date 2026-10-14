-- main.lua : the loop, the screens and the hud.
--
-- mode is "title", "play", "brewed" (the recipe was delivered in time) or
-- "cold" (the time ran out).
--
-- there are nine levels. `level` is the one being played and `unlocked`
-- the highest that may be: brewing a level unlocks the next. every level
-- has level_seconds on the clock and a par to beat (level_par). cartdata
-- slot 1 keeps `unlocked`, and slot 10+level the fastest brew of each
-- level, in frames, 0 when it has not been brewed.

cartdata("witchcap_1")

function _init()
 -- the tune keeps the first three channels and leaves one for sounds
 music(0,0,7)
 mode,mode_frames="title",0
 unlocked=mid(1,dget(1),9)
 level=unlocked
 reset_title()
end

-- `intro` counts the frames of a run that began at the title, where the
-- forest takes its shape as she arrives (unsettled, in forest.lua).
-- `from` is the mode the run was started in, or nothing for a run from
-- scratch.
function start_run(from)
 make_forest(flr(rnd(9999)))
 local was=witch.x
 reset_witch()
 if from then
  -- the hut is not put back: it is where it was beside her, on the
  -- title or in the last forest, in the middle of whatever step it was
  -- taking, and does not have to stride in from off the screen
  -- (keeping its place on the screen: the title's view is title_view
  -- pixels to the left of the place it follows, the game's 64)
  local shift=witch.x-was+(from=="title" and title_view-64 or 0)
  hut.x+=shift
  hut.body_x+=shift
  for foot in all(hut.feet) do
   foot.x+=shift
   -- and where a foot in the air is coming down
   foot.to_x=(foot.to_x or 0)+shift
  end
  -- and its smoke, and where it last saw her
  for puff in all(hut.smoke) do puff.x+=shift end
  hut.seen_x=witch.x
 else
  reset_hut()
 end
 intro=from=="title" and 0 or 999
 reset_effects()
 frames_left=level_seconds*60
 mode="play"
end

-- on the title and after a failure, up and down choose a level from
-- those unlocked. not left and right, which are for moving.
function choose_level()
 if btnp(3) then level=max(level-1,1) end
 if btnp(2) then level=min(level+1,unlocked) end
end

-- the level, with pico-8's down arrow (131) before it when there is a
-- lower one to choose and its up arrow (148) after it when a higher
function level_text()
 return (level>1 and "\131" or "  ").."level "..level
  ..(level<unlocked and "\148" or "  ")
end

-- what a recipe brews is settled by what went into it
potion_colours=split"8,9,10,11,12,14,13,7"
potion_names=split"crimson draught,amber tonic,golden elixir,green brew,blue philtre,rose cordial,violet tincture,moonlight essence"

function end_run(brewed)
 mode,mode_frames=brewed and "brewed" or "cold",0
 run_frames=level_seconds*60-frames_left
 best_frames=dget(10+level)
 new_best=brewed and (best_frames==0 or run_frames<best_frames)
 if new_best then
  best_frames=run_frames
  dset(10+level,best_frames)
 end
 if brewed and level==unlocked and level<9 then
  unlocked+=1
  dset(1,unlocked)
 end
 local kinds=0
 for slot in all(recipe) do kinds+=slot.kind end
 potion=kinds%8+1
 sfx(brewed and 2 or 5)
end

-- the victory, by mode_frames: the pot boils over in the potion's colour
-- for boil_frames, then goes up in a burst and the bottle rises out of it
-- to the middle of the screen, and then the words come
boil_frames,words_frame,again_frame=70,115,150

function update_victory()
 local x,y=pot_mouth()
 local colour=potion_colours[potion]
 if mode_frames<boil_frames and mode_frames%3==0 then
  burst(x,y,3,colour,1.4)
 elseif mode_frames==boil_frames then
  burst(x,y,40,colour,2.5)
  burst(x,y,15,7,1.5)
  shake=16
  sfx(4)
 end
end

function _update60()
 if mode=="title" then
  update_title()
 else
  update_effects()
 end
 if mode=="play" then
  update_witch()
  update_hut()
  if btnp(5) and not witch.sat then pick_mushroom() end
  frames_left=max(frames_left-1)
  intro+=1
  message_frames=max(message_frames-1)
  if deliver() then
   end_run(true)
  elseif frames_left==0 and #flights==0 then
   -- time is up, unless what she has delivered is still in the air on
   -- its way to the pot: then the potion is brewed when it lands
   end_run(false)
  end
 else
  mode_frames=min(mode_frames+1,300)
  if mode=="brewed" then
   update_victory()
  else
   choose_level()
  end
  -- a press does not count until the screen has been seen
  if mode_frames>(mode=="brewed" and again_frame or 30) and btnp(5) then
   -- from a brewed potion, on to the next level
   if mode=="brewed" then level=min(level+1,unlocked) end
   start_run(mode)
  end
 end
end

function seconds_text(frames)
 -- pico-8's hourglass (147) stands for seconds wherever a time is shown
 return flr(frames/6)/10 .."\147"
end

function print_centred(text,y,colour)
 print(text,64-#text*2,y,colour)
end

-- the recipe runs along the bottom of the screen, over the earth, and
-- leaves the sky to the hut and the moon
function draw_hud()
 rectfill(0,117,127,127,0)
 for number,slot in ipairs(recipe) do
  local x=number*11-8
  spr(63+slot.kind,x,119)
  -- yellow once it is in the basket, green once it is in the pot
  if slot.state>0 then
   rect(x-1,118,x+8,127,slot.state==2 and 11 or 10)
  end
 end
 -- which way the pot is: the cauldron, small, in a green glow, with an
 -- arrow on the side it lies
 local away=near(cauldron_x)-witch.x
 if abs(away)>70 then
  circfill(68,122,5,3)
  circ(68,122,5+t()*2%2,11)
  pal(5,0)
  sspr(112,16,16,16,64,118,8,8)
  pal(5,5)
  print(away>0 and ">" or "<",away>0 and 76 or 57,120,11)
 end
 print(ceil(frames_left/60),114,121,frames_left<600 and 8 or 7)
 -- the level, between the pot and the broom
 print("l"..level,83,121,6)
 -- the broom, and under it how rested it is
 -- (grey while it rests)
 local rested=1-witch.broom_wait/broom_rest
 if rested<1 then
  pal(10,5)
  pal(9,5)
  pal(4,5)
 end
 spr(21,95,118)
 pal(10,10)
 pal(9,9)
 pal(4,4)
 line(95,127,95+rested*10,127,rested==1 and 11 or 6)
end

function draw_cold()
 rectfill(14,38,113,92,0)
 rect(14,38,113,92,5)
 local delivered=0
 for slot in all(recipe) do
  if slot.state==2 then delivered+=1 end
 end
 print_centred("the pot went cold",43,8)
 print_centred(delivered.." of "..#recipe.." in the pot",53,7)
 -- try again, or pick another level that is unlocked
 print(level_text(),42,66,10)
 print("\151 to try it",38,80,6)
end

-- `pot_x` is where the pot is on the screen
function draw_victory(pot_x)
 local colour=potion_colours[potion]
 if mode_frames>=boil_frames then
  -- the bottle, drawn blue and shown in the potion's colour, rising
  -- from the pot to the middle of the screen at twice its size
  local share=min((mode_frames-boil_frames)/40,1)
  local pot_y=clearing_row*8+view_drop-40
  local x,y=pot_x+(64-pot_x)*share,pot_y+(20-pot_y)*share
  pal(12,colour)
  sspr(80,64,16,16,x-16,y,32,32)
  pal(12,12)
  -- and a ring of glints going round it
  for glint=1,6 do
   local angle=t()/3+glint/6
   pset(x+cos(angle)*24,y+16+sin(angle)*20,7)
  end
 end
 if mode_frames>=words_frame then
  rectfill(10,60,117,110,0)
  rect(10,60,117,110,colour)
  print_centred("you brewed a",64,7)
  print_centred(potion_names[potion],72,colour)
  -- green when it beat the level's par
  print_centred("in "..seconds_text(run_frames).." par "..level_par[level].."\147",82,
   run_frames<=level_par[level]*60 and 11 or 7)
  if new_best then
   print_centred("your fastest brew",90,10)
  else
   print_centred("best "..seconds_text(best_frames),90,6)
  end
  if mode_frames>again_frame then
   print(level<unlocked and "\151 on to level "..level+1
    or "\151 brew another",30,101,6)
  end
 end
end

function _draw()
 pal()
 if mode=="title" then
  draw_title()
  return
 end
 local camera_x=witch.x-64
 cls(1)
 -- from the back: stars, the moon, the trees and far bats; then the hut;
 -- then the world; then the leaves and bats nearest the eye
 draw_backdrop(camera_x,frames_left/60/level_seconds)
 draw_hut(camera_x)
 -- the world is drawn `view_drop` pixels down the screen, which also
 -- leaves room below it for the view to be shaken
 local view_x,view_y=camera_x+rnd(shake/4)-shake/8,rnd(shake/4)-shake/8-view_drop
 camera(view_x,view_y)
 draw_forest(camera_x)
 -- what poison does to all of that: its ripples go over the sky, the
 -- hut and the ground, and behind the mushrooms and the witch
 camera()
 draw_trip()
 camera(view_x,view_y)
 draw_mushrooms()
 draw_witch()
 draw_effects()
 -- what she says, over her head, in the world with her
 if message_frames>0 then
  local age=90-message_frames
  for letter=1,#message do
   local x,y=witch.x-#message*2,witch.y-24
   if message_drifts then
    -- each letter rising, drifting off with the breeze and wavering,
    -- a little out of step with the one before it
    x,y=message_x+age*0.35+sin(age/50+letter/7)*2,
     message_y-age*0.2+cos(age/40+letter/5)*1.5
   end
   print(sub(message,letter,letter),x+letter*4-4,y,message_colour)
  end
 end
 camera()
 draw_foreground(camera_x)
 draw_hud()
 if mode=="brewed" then
  draw_victory(near(cauldron_x)-camera_x)
 elseif mode=="cold" then
  draw_cold()
 end
end
