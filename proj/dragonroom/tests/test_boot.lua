local held,was=0,0
function btn() return held end
function btnp() return held&~was end
local function hold(button) held|=1<<button end
function sfx() end
music=sfx

local n=0
local game_update,game_draw=_update,_draw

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
 if n==10 then dump_screen("boot_title") hold(4) end
 if n==12 and title then printh("error: the press did not start the game") end
 if n>=220 and n<480 then
  local t=n-220
  for move in all(walk) do
   if t>=move[2] and t<move[3] then hold(move[1]) end
  end
  press(4,280,350)
  press(5,380,450)
 end
 if n==310 then dump_screen("boot_breath") end
 if n==425 then dump_screen("boot_dash") end
 game_update()
 game_draw()
 if n==490 then
  printh("ok boot")
  extcmd("shutdown")
 end
end
