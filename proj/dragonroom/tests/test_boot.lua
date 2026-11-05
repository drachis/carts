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
local game_update,game_draw=_update60,_draw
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

function _update60()
 run_frame(boot_frame)
end

local walk={
 {1,0,120},{3,120,240},{0,240,330},{2,330,420},{1,420,470},{0,470,520},
}

function boot_frame()
 n+=1
 for b=0,5 do was[b]=held[b] end
 held={}
 if n<=400 then
  if n%80==40 then held[1]=true end
  if n==30 then dump_screen("boot_pick") end
  if n%80==75 then dump_screen("pick_"..colours.name) end
 end
 if n==410 then expect_mode("pick") held[4]=true end
 press(4,410,440)
 if n>=440 and n<960 then
  local t=n-440
  for move in all(walk) do
   if t>=move[2] and t<move[3] then held[move[1]]=true end
  end
  press(4,560,700)
  press(5,760,900)
 end
 if n==450 then expect_mode("play") end
 if n==620 then dump_screen("boot_breath") end
 if n==850 then dump_screen("boot_wings") end
 if n==700 then dump_screen("boot_walk") end
 if n>=1000 and n<1300 then
  local t=n-1000
  if t%60==0 then
   set_colour(t\60+1)
   reset_breath()
  end
  if t%60<45 then held[4]=true held[0]=t%120<60 held[3]=true end
  if t%60==40 then dump_screen("breath_"..breath.name) end
 end
 if n==1300 then
  live_x,live_z,replay_end=dragon.x,dragon.z,1299+#recording
  start_play("replay")
  set_colour(1)
 end
 game_update()
 game_draw()
 if dumped then since_dump=0 end
 since_dump+=1
 if since_dump>6 and stat(1)>worst_cpu then worst_cpu,worst_at=stat(1),n end
 dumped=false
 if n==replay_end then
  expect_mode("replay")
  if abs(dragon.x-live_x)>0.001 or abs(dragon.z-live_z)>0.001 then
   printh("error: replay ended at "..dragon.x..","..dragon.z.." not "..live_x..","..live_z)
  end
 end
 if replay_end and n==replay_end+6 then
  expect_mode("play")
  printh("measure worst cpu "..worst_cpu.." at frame "..worst_at)
  if worst_cpu>0.9 then printh("error: a frame took "..worst_cpu.." of the cpu") end
  printh("ok boot")
  extcmd("shutdown")
 end
end
