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
 game_draw()
 play(600)
 local near=0
 for soldier in all(soldiers) do
  if soldier.state=="march" and dist(soldier.x,soldier.z,dragon.x,dragon.z)<swarm_ring+4 then near+=1 end
 end
 game_draw()
 dump_screen("swarm_ring")
 local striking
 play(120,0,function()
  for soldier in all(soldiers) do if soldier.swing>3 and not striking then striking=true game_draw() dump_screen("swarm_attack") end end
 end)
 if not striking then printh("error: no soldier struck in four seconds") end
 printh("measure gather: "..near.." of "..swarm_count.." round the dragon after 20 s, dragon "..dragon.hp.." of "..dragon_hp)
 if near<swarm_count/2 then printh("error: the swarm did not gather round the dragon") end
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
 dragon.throttle=0.5
 play(60,0)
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

local function barracks()
 fresh()
 local hall,far=buildings.hall,0
 for soldier in all(soldiers) do far=max(far,dist(soldier.x,soldier.z,hall.x,hall.z)) end
 printh("measure soldiers start at most "..far.."m from the barracks")
 if far>8 then printh("error: a soldier did not come out of the barracks") end
 for block in all(blocks) do if block.home then del(blocks,block) end end
 for soldier in all(soldiers) do fell_soldier(soldier) end
 play(swarm_corpse_frames+30)
 for soldier in all(soldiers) do
  if soldier.state!="dead" then printh("error: a soldier came back with the barracks razed") return end
 end
end

function _update()
 run_frame(function()
  gather()
  charge()
  shove()
  domino()
  barracks()
  printh("ok swarm")
  extcmd("shutdown")
 end)
end
