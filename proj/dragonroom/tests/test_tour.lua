local held,was=0,0
function btn() return held end
function btnp() return held&~was end
local function hold(button) held|=1<<button end
function sfx() end
music=sfx

local n,worst_cpu,since_dump,worst_at,dumped=0,0,0
local game_update,game_draw=_update,_draw
local real_dump=dump_screen
function dump_screen(name)
 dumped=true
 real_dump(name)
end

function _draw() end

function _update()
 run_frame(boot_frame)
end

function boot_frame()
 n+=1
 was,held=held,0
 if n==1 then start_pick() end
 if n==8 then dump_screen("tour_pick") hold(4) end
 if n==9 then start_play() end
 local tour=10
 if n>=tour and n<tour+150 then
  local t=n-tour
  if t%30==0 then
   set_colour(t\30+1)
   reset_breath()
  end
  if t%30<23 then hold(4) hold(3) if t%60<30 then hold(0) end end
  if t%30==20 then dump_screen("breath_"..breath.name) end
 end
 game_update()
 game_draw()
 if dumped then since_dump=0 end
 since_dump+=1
 if since_dump>6 and stat(1)>worst_cpu then worst_cpu,worst_at=stat(1),n end
 dumped=false
 if n==180 then
  printh("measure worst cpu "..worst_cpu.." at frame "..worst_at)
  if worst_cpu>0.9 then printh("error: a frame took "..worst_cpu.." of the cpu") end
  printh("ok tour")
  extcmd("shutdown")
 end
end
