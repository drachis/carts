-- victory.lua : the potion brewed, and the sequence that shows it off.
-- test carts that have no need of it include tests/stub_victory.lua
-- in its place, which saves them its tokens.

-- what a recipe brews is settled by what went into it
potion_colours=split"8,9,10,11,12,14,13,7"
potion_names=split"crimson draught,amber tonic,golden elixir,green brew,blue philtre,rose cordial,violet tincture,moonlight essence"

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

-- the potion, its cork's top middle at x,y. what went into it settles
-- its colour (potion), the shape of its bottle (one of five: half the
-- body's width, half its height, the neck's length) and a strangeness
-- in it: the bottle walking on little hen's legs, an eye inside that
-- looks about and blinks, or a mushroom of the recipe floating in it.
-- how fast it was brewed settles its mood: under par it is lively,
-- full to the shoulder, bobbing, its bubbles quick; over, it is drowsy,
-- half full, leaning, its bubbles slow.
potion_shapes={{12,11,6},{7,12,9},{15,8,5},{10,11,10},{12,9,7}}

function draw_potion(x,y)
 local half,tall,neck=unpack(potion_shapes[potion_kinds%5+1])
 local odd,quick=potion_kinds%4,potion_quick
 x+=quick and 0 or sin(t()/5)*3
 y+=quick and sin(t()*1.5)*2 or 0
 local body_y=y+neck+3
 local bottom=body_y+tall*2
 if odd==1 then
  -- legs, stepping in place
  for side=-1,1,2 do
   local lift=max(sin(t()*2+side/4))*3
   line(x+side*4,bottom-2,x+side*6,bottom+7-lift,14)
   line(x+side*6,bottom+7-lift,x+side*9,bottom+7-lift,14)
  end
 end
 -- the glass, white edged, and the liquid in its lower part
 ovalfill(x-half-1,body_y-1,x+half+1,bottom+1,7)
 ovalfill(x-half,body_y,x+half,bottom,1)
 clip(0,body_y+tall*(quick and 0.4 or 1)+sin(t())*1.5,128,128)
 ovalfill(x-half,body_y,x+half,bottom,potion_colours[potion])
 clip()
 rectfill(x-4,y+2,x+4,body_y+1,7)
 rectfill(x-3,y+3,x+3,body_y+1,1)
 rectfill(x-4,y-1,x+4,y+2,4)
 -- bubbles rising
 for bubble=0,2 do
  pset(x-half/2+bubble*half/2,bottom-2-(t()*(quick and 14 or 4)+bubble*7)%(tall*1.5),7)
 end
 local middle=body_y+tall
 if odd==2 then
  circfill(x,middle,3,7)
  if t()%3>0.15 then
   pset(x+cos(t()/4)*1.5,middle+sin(t()/3),0)
  else
   line(x-3,middle,x+3,middle,1)
  end
 elseif odd==3 then
  spr(63+recipe[1].kind,x-4,middle-4+sin(t()/2)*2)
 end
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
  draw_potion(x,y)
  -- and a ring of glints going round it
  for glint=1,6 do
   local angle=t()/3+glint/6
   pset(x+cos(angle)*24,y+20+sin(angle)*20,7)
  end
 end
 if mode_frames>=words_frame then
  rectfill(10,60,117,110,0)
  rect(10,60,117,110,colour)
  print_centred("you brewed a",64,7)
  print_centred((potion_quick and "lively " or "drowsy ")..potion_names[potion],72,colour)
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
