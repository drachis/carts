local held,was=0,0
function btn() return held end
function btnp() return held&~was end
local function hold(button) held|=1<<button end
function sfx() end
music=sfx

local n,worst_cpu,since_dump,live_x,live_z,replay_end,worst_at,dumped=0,0,0
local game_update,game_draw=_update,_draw
local real_dump=dump_screen
function dump_screen(name)
 dumped=true
 real_dump(name)
end

local function expect_mode(wanted)
 if mode!=wanted then
  printh("error: frame "..n.." is in mode "..tostr(mode)..", wanted "..wanted)
 end
end

local function press(button,from,to)
 if n>=from and n<to then hold(button) end
end

function _draw() end

function _update()
 run_frame(boot_frame)
end

local walk={
 {1,0,60},{3,60,120},{0,120,165},{2,165,210},{1,210,235},{0,235,260},
}

function boot_frame()
 n+=1
 was,held=held,0
 if n==1 then start_play() replay_end=0 end
 local tour=replay_end and replay_end+10 or 9999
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
 if replay_end and n==replay_end+165 then
  start_play()
  game_draw()
  dumped=true
 end
 if n==replay_end+170 then
  expect_mode("play")
  printh("measure worst cpu "..worst_cpu.." at frame "..worst_at)
  if worst_cpu>0.9 then printh("error: a frame took "..worst_cpu.." of the cpu") end
  printh("ok tour")
  extcmd("shutdown")
 end
end
