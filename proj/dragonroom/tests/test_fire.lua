function sfx() end
music=sfx

local held=0
local game_update,game_draw=_update,_draw
function btn() return held end
btnp=btn

function _draw() end

local function play(frames,input,each)
 for frame=1,frames do
  held=input or 0
  game_update()
  if each then each(frame) end
 end
end

local function fresh(colour,x,z,heading)
 held=0
 set_colour(colour or 1)
 start_play()
 for soldier in all(soldiers) do fell_soldier(soldier) soldier.clock=9999 end
 if x then
  dragon=new_dragon(x,z,heading)
  view=new_view(dragon)
 end
end

local function tally()
 local moving,debris,burning,lowest_top=0,0,0,0
 for block in all(blocks) do
  if block.moving then moving+=1 end
  if block.debris then debris+=1 end
  if block.fire>0 then burning+=1 end
 end
 return moving,debris,burning
end

local function of(name)
 local building=buildings[name]
 return building.x,building.z
end

local function burns()
 local x,z=of("cottage")
 fresh(1,x-6,z+5,0.125)
 local most=0
 play(90,16,function(frame)
  local _,_,burning=tally()
  most=max(most,burning)
  if frame==60 then game_draw() dump_screen("blocks_burning") end
 end)
 play(600,0)
 local _,debris=tally()
 local standing=0
 for block in all(blocks) do
  if block.kind==materials.wood and not block.debris then standing+=1 end
 end
 game_draw()
 dump_screen("blocks_burnt")
 printh("measure fire on the cottage: "..most.." blocks alight at once; after 20 s "..standing.." wooden blocks stand, "..debris.." debris")
 if most<2 then printh("error: the fire did not spread") end
 if standing>2 then printh("error: the cottage did not burn down") end
end

local function stone_resists(colour,name)
 local x,z=of("wall")
 fresh(colour,x,z+6.5,0.25)
 local start=0
 for block in all(blocks) do if block.kind==materials.stone then start+=block.hp end end
 play(150,16)
 local left=0
 for block in all(blocks) do if block.kind==materials.stone then left+=block.hp end end
 printh("measure "..name.." on stone: "..flr(start-left).." of "..flr(start).." hp")
 return start-left
end

function _update()
 run_frame(function()
  burns()
  local fire,acid=stone_resists(1,"fire"),stone_resists(5,"acid")
  if acid<=fire*3 then printh("error: acid does not eat stone more than fire") end
  local rubble=0
  for block in all(blocks) do if block.debris and block.kind==materials.stone then rubble+=1 end end
  game_draw()
  dump_screen("stone_rubble")
  printh("measure acid on the wall left "..rubble.." rubble cubes")
  if rubble==0 then printh("error: acid on stone left no rubble") end
  printh("ok fire")
  extcmd("shutdown")
 end)
end
