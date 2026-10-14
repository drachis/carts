-- victory.lua : the potion brewed, and the sequence that shows it off.
-- test carts that have no need of it include tests/stub_victory.lua
-- in its place, which saves them its tokens.

-- what a recipe brews is settled by what went into it. its colour is
-- the mushrooms' colours mixed as paints mix, round a wheel of hues:
-- each family has its hue (the moonpuffs, white, have none), and the
-- potion is the hue between them, so red and blue brew purple, blue
-- and gold green, red and gold amber. its glints are the colour across
-- the wheel from it, and its bubbles are the mushrooms' own colours.
potion_wheel=split"8,9,10,11,11,12,12,13,2,14"
family_hues=split"0,0.6,0.16,-1,0.72,0.33,0.08"
potion_names={[8]="crimson draught",[9]="amber tonic",[10]="golden elixir",
 [11]="green brew",[12]="blue philtre",[13]="violet tincture",[2]="plum syrup",
 [14]="rose cordial",[7]="moonlight essence"}

function settle_potion()
 local x,y=0,0
 potion_kinds=0
 for slot in all(recipe) do
  local hue=family_hues[(slot.kind-1)\4+1]
  if hue>=0 then
   x+=cos(hue)
   y+=sin(hue)
  end
  potion_kinds+=slot.kind
 end
 -- moonpuffs alone, or hues that cancel out: moonlight
 potion_colour,potion_glint=7,13
 if abs(x)+abs(y)>0.1 then
  local spoke=flr(atan2(x,y)*10+0.5)
  potion_colour,potion_glint=potion_wheel[spoke%10+1],potion_wheel[(spoke+5)%10+1]
 end
end

-- the victory, by mode_frames: the pot boils over in the potion's colour
-- for boil_frames, then goes up in a burst and the bottle rises out of it
-- to the middle of the screen, and then the words come
boil_frames,words_frame,again_frame=70,115,150

function update_victory()
 local x,y=pot_mouth()
 local colour=potion_colour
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
 ovalfill(x-half,body_y,x+half,bottom,potion_colour)
 -- and through it two slow swirls, in the colours of the first and the
 -- last mushrooms that went in
 for swirl=0,1 do
  local colour=family_colours[(recipe[swirl==0 and 1 or #recipe].kind-1)\4+1]
  for across=-half*0.7,half*0.7 do
   pset(x+across,body_y+tall*(1.35+swirl*0.3)+sin(across/half/2+t()/3+swirl/2)*tall*0.25,colour)
  end
 end
 clip()
 rectfill(x-4,y+2,x+4,body_y+1,7)
 rectfill(x-3,y+3,x+3,body_y+1,1)
 rectfill(x-4,y-1,x+4,y+2,4)
 -- bubbles rising, in the colours of the mushrooms that went in
 for bubble=0,2 do
  circfill(x-half/2+bubble*half/2,bottom-2-(t()*(quick and 14 or 4)+bubble*7)%(tall*1.5),1,
   family_colours[(recipe[bubble%#recipe+1].kind-1)\4+1])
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
 local colour=potion_colour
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
   pset(x+cos(angle)*24,y+20+sin(angle)*20,potion_glint)
  end
 end
 if mode_frames>=words_frame then
  rectfill(10,60,117,110,0)
  rect(10,60,117,110,colour)
  print_centred("you brewed a",64,7)
  print_centred((potion_quick and "lively " or "drowsy ")..potion_names[potion_colour],72,colour)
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
