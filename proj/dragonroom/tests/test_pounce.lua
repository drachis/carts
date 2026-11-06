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
 set_colour(1)
 start_play()
 for soldier in all(soldiers) do fell_soldier(soldier) soldier.clock=9999 end
 dragon=new_dragon(x,z,heading)
 view=new_view(dragon)
end

local function leap()
 fresh(6,12.5,0)
 local start_x,highest,airborne,stretch,landed=dragon.x,0,0,0
 play(3,32)
 play(60,0,function(frame)
  highest=max(highest,dragon.hop)
  if dragon.hop>0 then airborne+=1 end
  if airborne>0 and dragon.hop<=0 and not landed then landed=frame end
  for leg in all(dragon.legs) do
   local _,_,_,length=knee_of(dragon,leg)
   stretch=max(stretch,length/(2*leg_bone))
  end
  if frame%3==0 and frame<40 then game_draw() dump_screen("pounce_"..frame) end
 end)
 local travelled=dragon.x-start_x
 printh("measure pounce: "..flr(highest*100)/100 .."m high, "..airborne.." frames in the air, "
  ..flr(travelled*10)/10 .."m forward, legs to "..flr(stretch*100).."% of their reach")
 if highest<1 then printh("error: the pounce rose only "..highest.."m") end
 if travelled<3 then printh("error: the pounce carried only "..travelled.."m") end
 if stretch>1 then printh("error: a leg stretched past its bones in the pounce") end
 if dragon.hop>0 or dragon.vy!=0 then printh("error: the dragon never came down") end
end

function _update()
 run_frame(function()
  leap()
  printh("ok pounce")
  extcmd("shutdown")
 end)
end
