-- test_boot.lua : the real cart from its first frame, a scripted run through
-- the room (run, jump into the pillar, wall jump, dash both ways), then a
-- replay of that run through the game's own replay, which must end where
-- the live run did on the same frame.
-- the replay starts with O held, as when it is chosen from the pause menu,
-- and that held press must not interrupt it (the menu owns that press).
-- the script is frame,buttons pairs; buttons are btn()'s bitmask:
-- 1 left, 2 right, 8 down, 16 O (jump; down+O on the ground and O in
-- the air dash).

local held,n=0,0
function btn(i)
 if i then return held&(1<<i)>0 end
 return held
end
function btnp(i) return i and false or 0 end
function sfx() end
music=sfx

local script=split("1,2,70,18,112,2,118,18,130,1,170,17,185,1,220,25,240,0,250,34,252,2,260,2,300,26,320,0")
local function scripted(frame)
 local mask=0
 for i=1,#script,2 do
  if frame>=script[i] then mask=script[i+1] end
 end
 return mask
end

local game_update,game_draw=_update60,_draw
function _draw() end

local live_end,run_length=nil,360
function _update60()
 run_frame(function()
  n+=1
  if n==1 then start_filth=filth_left end
  held=mode=="play" and scripted(n) or n<=run_length+6 and 16 or 0
  game_update()
  game_draw()
  if n==60 then dump_screen("boot_run") end
  if n==100 then dump_screen("boot_wall") printh("frame 100: "..hero.state) end
  if n==254 then dump_screen("boot_attack") end
  if n==124 then dump_screen("boot_wall_jump") printh("frame 124: "..hero.state.." vx "..hero.vx) end
  if n==run_length then
   live_end=hero.x..","..hero.y..", dust "..filth_left
   printh("live run ends at "..live_end.." after "..#recording.." recorded frames")
   held=16
   start_room("replay")
   printh((filth_left==start_filth and "pass" or "error")..": the replay starts with the dust back ("..filth_left.." of "..start_filth..")")
  end
  if n==run_length+20 and mode!="replay" then printh("error: the menu's O press, still held as replay began, interrupted it") end
  if n==run_length+50 then dump_screen("boot_replay") end
  if n==run_length*2 then
   local replay_end=hero.x..","..hero.y..", dust "..filth_left
   printh((replay_end==live_end and "pass" or "error")..": replay ends at "..replay_end..", live at "..live_end)
   printh("ok boot")
   extcmd("shutdown")
  end
 end)
end
