-- hutcheck.lua : not a test of what the hut should do, but a record of
-- what it does, frame by frame, to tell whether a refactor of hut.lua has
-- changed anything. the clock is the frame count and the random numbers
-- are seeded, so that two runs of the same code print the same lines. the
-- witch is moved by a script through standing, walking, running, a broom's
-- flight, turning about, standing at a mushroom, a brewed potion and the
-- title. each frame prints the hut's state and a checksum of the screen
-- with only the hut drawn on it. compare the log, hutcheck.p8l, before and
-- after: py hutcheck.py.

local frame=0
function t() return frame/60 end
function sfx() end
music=sfx
dset=sfx

function _draw() end

function _update60()
 run_frame(hut_frame)
end

-- the witch's speed for each stretch of frames, and the mode
local script=split("100,0,play|150,1.25,play|80,3.2,play|90,0,play|180,-1.25,play|60,-3,play|200,0,play|40,0.5,play|60,0,play|150,0,brewed|300,0,title","|")
local stretch,left=1,0

function hut_frame()
 frame+=1
 if frame==1 then
  srand(7)
  level,unlocked=5,5
  start_run()
  memset(0x2000,0,0x800)
  for column=0,127 do
   mset(column,12,16)
   for row=13,15 do mset(column,row,17) end
  end
  -- a step up, and a mushroom to stand at
  for column=70,80 do mset(column,11,16) end
  mushrooms={{x=cauldron_x-150,y=96,kind=1}}
  reset_witch()
 end
 if left<=0 then
  if not script[stretch] then
   printh("ok hutcheck")
   extcmd("shutdown")
   return
  end
  left,pace,mode=unpack(split(script[stretch]))
  stretch+=1
  if mode=="title" then reset_title() end
 end
 left-=1
 if mode=="title" then
  update_title()
  cls(1)
  draw_title_hut(witch.x-title_view)
 else
  witch.x+=pace
  witch.y=ground_top(witch.x)
  update_hut()
  cls(1)
  draw_hut(witch.x-64)
 end
 local sum=0
 for address=0x6000,0x7ffc,4 do sum=bxor(rotl(sum,1),$address) end
 local line=frame.." "..tostr(sum,true).." "..hut.x.." "..hut.body_x.." "..hut.turn.." "..hut.walk
  .." "..hut.sway.." "..hut.rise.." "..hut.sink.." "..hut.settle.." "..#hut.smoke
 for foot in all(hut.feet) do line..=" "..foot.x.." "..foot.step.." "..(foot.to_x or "") end
 printh(line)
end
