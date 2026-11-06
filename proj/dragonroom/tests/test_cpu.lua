local n,worst=0,0
function btn() return 18 end
local game_update,game_draw=_update,_draw
function _draw() end
function _update()
 run_frame(function()
  if n==0 then start_play() menu_held=0 end
  n+=1
  game_update()
  game_draw()
  if n>30 then worst=max(worst,stat(1)) end
  if n==300 then
   if worst>0.9 then printh("error: a frame took "..worst.." of the cpu") end
   printh("ok cpu, worst frame "..worst)
   extcmd("shutdown")
  end
 end)
end
