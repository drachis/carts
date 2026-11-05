local held,was={},{}
function btn(i)
 if i then return held[i] or false end
 local mask=0
 for b=0,5 do if held[b] then mask|=1<<b end end
 return mask
end
function btnp(i)
 if i then return held[i] and not was[i] end
 local mask=0
 for b=0,5 do if held[b] and not was[b] then mask|=1<<b end end
 return mask
end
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
 if n>=from and n<to then held[button]=true end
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
 for b=0,5 do was[b]=held[b] end
 held={}
 if n<=200 then
  if n%40==20 then held[1]=true end
  if n==15 then dump_screen("boot_pick") end
  if n%40==37 then dump_screen("pick_"..colours.name) end
 end
 if n==205 then expect_mode("pick") held[4]=true end
 press(4,205,220)
 if n>=220 and n<480 then
  local t=n-220
  for move in all(walk) do
   if t>=move[2] and t<move[3] then held[move[1]]=true end
  end
  press(4,280,350)
  press(5,380,450)
 end
 if n==225 then expect_mode("play") end
 if n==310 then dump_screen("boot_breath") end
 if n==425 then dump_screen("boot_dash") end
 if n==350 then dump_screen("boot_walk") end
 if n==490 then
  live_x,live_z=dragon.x,dragon.z
  start_play("replay")
  set_colour(1)
 end
 local tour=replay_end and replay_end+10 or 9999
 if n>=tour and n<tour+150 then
  local t=n-tour
  if t%30==0 then
   set_colour(t\30+1)
   reset_breath()
  end
  if t%30<23 then held[4]=true held[0]=t%60<30 held[3]=true end
  if t%30==20 then dump_screen("breath_"..breath.name) end
 end
 game_update()
 game_draw()
 if dumped then since_dump=0 end
 since_dump+=1
 if since_dump>6 and stat(1)>worst_cpu then worst_cpu,worst_at=stat(1),n end
 dumped=false
 if not replay_end and mode=="replay" and frame==#recording then
  replay_end=n
  if abs(dragon.x-live_x)>0.001 or abs(dragon.z-live_z)>0.001 then
   printh("error: replay ended at "..dragon.x..","..dragon.z.." not "..live_x..","..live_z)
  end
 end
 if replay_end and n==replay_end+165 then
  start_play()
  game_draw()
  dumped=true
 end
 if replay_end and n==replay_end+170 then
  expect_mode("play")
  printh("measure worst cpu "..worst_cpu.." at frame "..worst_at)
  if worst_cpu>0.9 then printh("error: a frame took "..worst_cpu.." of the cpu") end
  printh("ok boot")
  extcmd("shutdown")
 end
end
