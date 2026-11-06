function reset_sheep() end
update_sheep,add_sheep=reset_sheep,reset_sheep
local frame,sec,steps,done,game_update=0,0,{},nil,_update
local plans=split("0.875/35:4|60:0|50:16|40:18|55:0,0.875/20:4|10:0|3:32|60:0|3:32|60:0|84:16,0.125/30:4|30:0|80:16|10:8|90:32",",",false)
function btn()
 local left=frame%240
 for step in all(steps) do
  local frames,buttons=unpack(split(step,":"))
  if left<frames then return buttons end
  left-=frames
 end
 return 0
end
btnp=btn
function _update()
 if frame%240==0 and not done then
  if sec>0 then extcmd("video") end
  sec+=1
  if sec>#plans then
   done=frame
  else
   local heading,script=unpack(split(plans[sec],"/",false))
   steps=split(script,"|",false)
   start_play()
   menu_held,dragon.heading=0,tonum(heading)
   for number,soldier in ipairs(soldiers) do soldier.x,soldier.z=31+number%6*1.5,29+number\6*1.5 end
   printh("started","cap",true)
   extcmd("set_filename","dragonroom_"..sec)
   extcmd("rec")
  end
 end
 frame+=1
 if done then
  if frame>done+90 then
   printh("ok cap","cap")
   extcmd("shutdown")
  end
  return
 end
 game_update()
 if frame%240==120 then extcmd("screen") end
end
