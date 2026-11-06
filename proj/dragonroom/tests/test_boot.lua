local held,was=0,0
function btn() return held end
function btnp() return held&~was end
local function hold(button) held|=1<<button end
function sfx() end
music=sfx

local n,live_x,live_z,replay_end=0
local game_update,game_draw=_update,_draw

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
 if n<=200 then
  if n%40==20 then hold(1) end
  if n==15 then dump_screen("boot_pick") end
  if n%40==37 then dump_screen("pick_"..colours.name) end
 end
 if n==205 then expect_mode("pick") hold(4) end
 press(4,205,220)
 if n>=220 and n<480 then
  local t=n-220
  for move in all(walk) do
   if t>=move[2] and t<move[3] then hold(move[1]) end
  end
  press(4,280,350)
  press(5,380,450)
 end
 if n==225 then expect_mode("play") end
 if n==310 then dump_screen("boot_breath") end
 if n==425 then dump_screen("boot_dash") end
 if n==490 then
  live_x,live_z=dragon.x,dragon.z
  start_play("replay")
 end
 game_update()
 game_draw()
 if not replay_end and mode=="replay" and frame==#recording then
  replay_end=n
  if abs(dragon.x-live_x)>0.001 or abs(dragon.z-live_z)>0.001 then
   printh("error: replay ended at "..dragon.x..","..dragon.z.." not "..live_x..","..live_z)
  end
 end
 if replay_end and n==replay_end+6 then
  expect_mode("play")
  printh("ok boot")
  extcmd("shutdown")
 end
end
