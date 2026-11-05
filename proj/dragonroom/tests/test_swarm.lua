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

local function gather()
 fresh()
 play(300)
 local near=0
 for soldier in all(soldiers) do
  if soldier.state=="march" and dist(soldier.x,soldier.z,dragon.x,dragon.z)<swarm.ring+1.5 then near+=1 end
 end
 game_draw()
 dump_screen("swarm_ring")
 printh("measure gather: "..near.." of "..swarm.count.." round the dragon after 10 s, dragon "..dragon.hp.." of "..dragon_hp)
 if near<swarm.count/2 then printh("error: the swarm did not gather round the dragon") end
 if dragon.hp>=dragon_hp then printh("error: the swarm never wounded the dragon") end
end

local function charge()
 fresh()
 dragon=new_dragon(5,12.5,0)
 view=new_view(dragon)
 line_up(10,2,0.6)
 local thrown,stopped,slowest=0,0,1
 play(45,32,function(frame)
  thrown=max(thrown,count(nil))
  if hitstop>0 then stopped+=1 end
  if frame>12 then slowest=min(slowest,dragon.speed) end
  if frame==20 or frame==26 then game_draw() dump_screen("swarm_charge_"..frame) end
 end)
 local flung=0
 for at=1,10 do if soldiers[at].state!="march" then flung+=1 end end
 printh("measure dash through ten: "..flung.." flung, "..thrown.." in the air at once, "..stopped.." frozen frames, slowest "..slowest)
 if flung<8 then printh("error: the dash flung only "..flung.." of ten") end
 if stopped==0 then printh("error: hitting the crowd never froze the frame") end
end

local function shove()
 fresh()
 dragon=new_dragon(5,12.5,0)
 line_up(3,2.5,0.6)
 play(60,2)
 if count(nil)>0 then printh("error: walking into the swarm threw it") end
end

local function domino()
 fresh()
 line_up(2,6,1.2)
 throw_soldier(soldiers[1],0,0)
 soldiers[1].x,soldiers[1].z,soldiers[1].y=soldiers[2].x-cos(dragon.heading)*1.5,soldiers[2].z-sin(dragon.heading)*1.5,1
 soldiers[1].vx,soldiers[1].vz=cos(dragon.heading)*0.4,sin(dragon.heading)*0.4
 play(10)
 if soldiers[2].state=="march" then printh("error: a thrown body did not knock down the one it hit") end
end

local function burn(colour)
 fresh(colour)
 line_up(6,3,0.5)
 local burning,frames=0
 play(120,16,function(frame)
  burning=max(burning,count("burning"))
  for cell,heat in pairs(heat_at) do hottest=max(hottest or 0,heat) end
  for soldier in all(soldiers) do if soldier.state=="march" then lowest=min(lowest or 99,soldier.hp) end end
  if not frames and count("dead")>#soldiers-6 then frames=frame end
  if colour==1 and frame==25 then game_draw() dump_screen("swarm_burning") end
 end)
 printh("measure "..breath.name.." on six: first fell at "..tostr(frames)..", "..burning.." burning at once, "
  ..(count("dead")-(#soldiers-6)).." fell, hottest cell "..tostr(hottest)..", lowest hp "..tostr(lowest))
 hottest,lowest=nil,nil
 if not frames then printh("error: "..breath.name.." felled no one") end
 if breath.ignites>0 and burning==0 then printh("error: "..breath.name.." set no one burning") end
end

local function crushed()
 fresh()
 line_up(1,9,0)
 local leg=dragon.legs[1]
 play(40,2,function()
  if leg.step==1 and soldiers[1].state=="march" then soldiers[1].x,soldiers[1].z=leg.x,leg.z end
 end)
 if soldiers[1].state!="dead" then printh("error: a foot came down on a soldier and he stood") end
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

function _update()
 run_frame(function()
  gather()
  charge()
  shove()
  domino()
  for colour=1,#dragon_colours do burn(colour) end
  crushed()
  overrun()
  printh("ok swarm")
  extcmd("shutdown")
 end)
end
