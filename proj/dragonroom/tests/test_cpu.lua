function sfx() end
music=sfx

local n,colour,worst_update,worst_total=0,0,0,0
local held=0
local game_update,game_draw=_update,_draw
function btn() return held end
btnp=btn

function _draw() end

function next_colour()
 colour+=1
 if colour>#dragon_colours then
  printh("ok cpu")
  extcmd("shutdown")
  return
 end
 set_colour(colour)
 held=0
 start_play()
 n,worst_update,worst_total=0,0,0
end

function cpu_frame()
 n+=1
 held=n%120<60 and 18 or 24
 game_update()
 local after_update=stat(1)
 game_draw()
 local after_draw=stat(1)
 if n>30 then
  worst_update=max(worst_update,after_update)
  worst_total=max(worst_total,after_draw)
 end
 if n==150 then
  printh("measure "..breath.name..": update "..flr(worst_update*100).."%, frame "..flr(worst_total*100)
   .."%, "..#puffs.." puffs, "..#marks.." marks")
  if worst_total>0.9 then printh("error: "..breath.name.." takes "..worst_total.." of a frame") end
  next_colour()
 end
end

local started
function _update()
 if not started then
  started=true
  next_colour()
 end
 run_frame(cpu_frame)
end
