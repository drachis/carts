local frame,held=0,0
function t() return frame/30 end
function sfx() end
local real_stat=stat
function stat(n) if n==1 then return 0 end return real_stat(n) end
music=sfx
function btn(i) if i then return held&1<<i>0 end return held end
local was=0
function btnp(i) local fresh=held&~was if i then return fresh&1<<i>0 end return fresh end

local game_update,game_draw=_update,_draw
function _draw() end
function _update() run_frame(golden_frame) end

local play="60,2|40,34|20,0|60,16|30,24|1,32|20,0|40,36|60,17|30,0|50,40|40,20|30,0"
local script=""
for colour=1,5 do
 script..="1,-1|10,0|"
 for right=2,colour do script..="1,2|4,0|" end
 script..="1,16|10,0|"..play.."|"
end
script=split(script.."1,-2","|")
local stretch,left,input=1,0,0

function golden_frame()
 frame+=1
 if left<=0 then
  left,input=unpack(split(script[stretch]))
  stretch+=1
  if input==-1 then start_pick() input=0 end
  if input==-2 then
   printh("ok golden")
   extcmd("shutdown")
   return
  end
 end
 left-=1
 was,held=held,input
 game_update()
 game_draw()
 local sum,crowd=0,0
 for address=0x6000,0x7ffc,4 do sum=bxor(rotl(sum,1),$address) end
 for soldier in all(soldiers) do crowd+=soldier.x+soldier.z*3+soldier.y*7 end
 printh(frame.." "..tostr(sum,true).." "..tostr(mode).." "..dragon.x.." "..dragon.z.." "..dragon.heading.." "..dragon.speed
  .." "..dragon.hp.." "..#puffs.." "..#blocks.." "..crowd.." "..hitstop)
end
