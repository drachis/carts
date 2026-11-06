function sfx() end
local game_update=_update
function btn() return 4 end
btnp=btn
function _draw() end
function _update()
 run_frame(function()
  start_play() menu_held=0
  local least,most=9,0
  for frame=1,90 do
   game_update()
   if frame>45 then
    for leg in all(dragon.legs) do
     if leg.front then
      local _,_,_,length=knee_of(dragon,leg)
      least,most=min(least,length/(2*leg_bone)),max(most,length/(2*leg_bone))
     end
    end
   end
  end
  printh("measure front legs while galloping: "..flr(least*100).."% to "..flr(most*100).."% of their length")
  printh("ok elbow")
  extcmd("shutdown")
 end)
end
