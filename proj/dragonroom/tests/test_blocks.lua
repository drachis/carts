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

local function stands()
 fresh()
 local start=#blocks
 play(150)
 local moving,debris=tally()
 game_draw()
 dump_screen("blocks_standing")
 printh("measure standing: "..#blocks.." blocks, "..moving.." moving after 5 s")
 if moving>0 or debris>0 or #blocks!=start then printh("error: the buildings did not stand on their own") end
end

local function dash_into(name,dump)
 local x,z=of(name)
 fresh(1,x-9,z,0)
 local start,slowest,flung=#blocks,1,0
 play(60,34,function(frame)
  if frame>15 then slowest=min(slowest,dragon.speed) end
  local moving=tally()
  flung=max(flung,moving)
  if dump and (frame==30 or frame==36 or frame==50) then game_draw() dump_screen(dump.."_"..frame) end
 end)
 play(60)
 local _,debris=tally()
 printh("measure dash into the "..name..": "..flung.." blocks moving at once, "..debris.." pieces of debris, slowest "..slowest)
 if flung==0 then printh("error: dashing into the "..name.." moved nothing") end
 return slowest,debris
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

local function blocked()
 local x,z=of("tower")
 fresh(1,x-6,z,0)
 local deepest=0
 play(120,2,function()
  deepest=max(deepest,1.2-dist(dragon.x,dragon.z,x,z))
 end)
 local moving=tally()
 printh("measure walking into the tower: chest "..deepest.."m inside its edge, "..moving.." blocks moving")
 if moving>0 then printh("error: walking into the tower knocked it") end
 if deepest>0.5 then printh("error: the dragon walked into the tower") end
end

function _update()
 run_frame(function()
  stands()
  local wood_slow,wood_debris=dash_into("cottage","blocks_wood")
  local stone_slow=dash_into("tower","blocks_stone")
  if stone_slow>=wood_slow then printh("error: stone stopped the dragon no harder than wood") end
  if wood_debris==0 then printh("error: the dash did not break the wooden walls") end
  burns()
  local fire,acid=stone_resists(1,"fire"),stone_resists(5,"acid")
  if acid<=fire*3 then printh("error: acid does not eat stone more than fire") end
  blocked()
  printh("ok blocks")
  extcmd("shutdown")
 end)
end
