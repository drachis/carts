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

local function fresh(x,z,heading)
 held=0
 start_play()
 for soldier in all(soldiers) do fell_soldier(soldier) soldier.clock=9999 end
 dragon=new_dragon(x,z,heading)
 view=new_view(dragon)
end

local function slam_crowd()
 fresh(6,12.5,0)
 for at=1,8 do
  local soldier=soldiers[at]
  spawn_soldier(soldier)
  soldier.x,soldier.z=11+at%3*0.7,10.5+at*0.5
 end
 local thrown,frozen=0,0
 play(3,32)
 play(40,0,function()
  if dragon.vy<0 and dragon.hop<0.6 then soldiers[1].x,soldiers[1].z=dragon.x,dragon.z end
  local flying=0
  for soldier in all(soldiers) do if not soldier.state then flying+=1 end end
  thrown=max(thrown,flying)
  if hitstop>0 then frozen+=1 end
 end)
 printh("measure slam: "..thrown.." thrown at once, "..frozen.." frozen frames, the one under it "..tostr(soldiers[1].corpse))
 if thrown<3 then printh("error: the slam threw only "..thrown) end
 if frozen<3 then printh("error: the slam froze only "..frozen.." frames") end
 if soldiers[1].corpse!=crush_corpse then printh("error: the slam did not crush the soldier under it") end
end

local function slam_cottage()
 local cottage=buildings.cottage
 fresh(cottage.x-8.5,cottage.z,0)
 local moved=0
 play(3,32)
 play(60,0,function()
  for block in all(blocks) do if block.moving then moved+=1 end end
 end)
 game_draw()
 dump_screen("pounce_cottage")
  if moved==0 then printh("error: the slam beside the cottage moved nothing") end
end

local function sheep()
 fresh(25,25,0)
 dragon.hp=50
 local lamb=flock[1]
 play(10,16,function()
  local x,_,z=mouth_of(dragon)
  if dragon.hp==50 then lamb.x,lamb.z=x,z end
 end)
 printh("measure eating a sheep: health 50 to "..dragon.hp)
 if dragon.hp<=50 then printh("error: eating a sheep did not heal") end
 lamb.x,lamb.z=dragon.x,dragon.z+3
 play(30)
 local away=dist(lamb.x,lamb.z,dragon.x,dragon.z)
 printh("measure a scared sheep ran to "..away.."m")
 if away<=3 then printh("error: the sheep did not run from the dragon") end
end

function _update()
 run_frame(function()
  slam_crowd()
  slam_cottage()
  sheep()
  printh("ok slam")
  extcmd("shutdown")
 end)
end
