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

local function fresh(colour)
 held=0
 set_colour(colour or 1)
 start_play()
end

local function count(wanted)
 local total=0
 for soldier in all(soldiers) do
  if soldier.state==wanted then total+=1 end
 end
 return total
end

local function line_up(number,ahead,gap)
 for at=1,number do
  local soldier=soldiers[at]
  soldier.x=dragon.x+cos(dragon.heading)*(ahead+at*gap)
  soldier.z=dragon.z+sin(dragon.heading)*(ahead+at*gap)
  soldier.state,soldier.y="march",0
 end
 for at=number+1,#soldiers do fell_soldier(soldiers[at]) soldiers[at].clock=9999 end
end

local function burn(colour)
 fresh(colour)
 dragon=new_dragon(12.5,12.5,0.625)
 view=new_view(dragon)
 line_up(6,3,0.5)
 local burning,frames=0
 play(120,16,function(frame)
  burning=max(burning,count("burning"))
  if not frames and count("dead")>#soldiers-6 then frames=frame end
  if colour==1 and frame==25 then game_draw() dump_screen("swarm_burning") end
 end)
 printh("measure "..breath.name.." on six: first fell at "..tostr(frames)..", "..burning.." burning at once, "
  ..(count("dead")-(#soldiers-6)).." fell")
 if not frames then printh("error: "..breath.name.." felled no one") end
 if breath.ignites>0 and burning==0 then printh("error: "..breath.name.." set no one burning") end
 for at=1,6 do
  local soldier=soldiers[at]
  if soldier.state=="dead" and soldier.corpse!=breath.corpse then printh("error: "..breath.name.." left corpse "..soldier.corpse) end
 end
 play(45)
 game_draw()
 dump_screen("corpse_"..breath.name)
end

local function crushed()
 fresh()
 line_up(1,9,0)
 local leg=dragon.legs[1]
 dragon.throttle=0.5
 play(40,0,function()
  if leg.step==1 and soldiers[1].state=="march" then soldiers[1].x,soldiers[1].z=leg.x,leg.z end
 end)
 if soldiers[1].state!="dead" or soldiers[1].corpse!=crush_corpse then printh("error: a foot came down on a soldier and did not crush him") end
end

local function overrun()
 fresh()
 dragon.hp=1
 local restarted,shown
 play(400,0,function(frame)
  if dragon.hp<=0 and not shown then
   shown=true
   game_draw()
   dump_screen("swarm_wins")
  end
  if shown and dragon.hp==dragon_hp and not restarted then restarted=frame end
 end)
 if not restarted then printh("error: the scene did not restart after the horde won") end
end

local function overheat()
 fresh(1)
 local vented,hot_at,locked
 play(200,16,function(frame)
  if dragon.wings>0.5 and not vented then vented=frame end
  if dragon.overheat>0 and not hot_at then hot_at=frame end
  if dragon.overheat>1 and dragon.overheat<overheat_frames and dragon.breathing then locked=true end
 end)
 printh("measure fire nonstop: wings open at "..tostr(vented)..", overheated at "..tostr(hot_at))
 if not hot_at then printh("error: breathing fire nonstop never overheated") end
 if not vented or not hot_at or vented>=hot_at then printh("error: the wings did not open to vent before overheating") end
 if locked then printh("error: the dragon breathed while overheated") end
 dragon.heat,dragon.overheat=0.999,0
 play(1,16)
 if dragon.overheat==0 then printh("error: full heat did not overheat") end
 play(overheat_frames+1,16)
 if not dragon.breathing then printh("error: the dragon could not breathe after cooling") end
end

function _update()
 run_frame(function()
  for colour=1,#dragon_colours do burn(colour) end
  crushed()
  overheat()
  overrun()
  printh("ok burn")
  extcmd("shutdown")
 end)
end
