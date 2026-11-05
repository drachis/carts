function sfx() end
music=sfx

local held=0
local game_update,game_draw=_update,_draw
function btn() return held end
btnp=btn

function _draw() end

local function play(frames,input,each)
 for frame=1,frames do
  held=input or 0
  game_update()
  if each then each(frame) end
 end
end

local function fresh(colour)
 held=0
 set_colour(colour or 1)
 start_play()
end

local function approach()
 fresh()
 local first_strike,closest
 play(240,0,function(frame)
  local _,distance=nearest_foot(dragon)
  closest=min(closest or 99,distance)
  if not first_strike and dragon.hp<dragon_hp then first_strike=frame end
  if frame==40 then game_draw() dump_screen("knight_walk") end
 end)
 printh("measure approach: first blow at frame "..tostr(first_strike)..", closest to a foot "..closest
  .."m, dragon "..dragon.hp.." of "..dragon_hp)
 if not first_strike then printh("error: the knight never struck the dragon") end
 if closest<knight.reach*0.7 then printh("error: the knight walked into the dragon's foot") end
 for clock,name in pairs{[30]="knight_strike",[70]="knight_guard",[86]="knight_gather",[95]="knight_lunge"} do
  while foe.clock!=clock do play(1) end
  if name=="knight_strike" then foe.swing=8 end
  game_draw()
  dump_screen(name)
 end
end

local function breathe_on(colour)
 local text,felled="",false
 for ahead in all{3.5,5,7} do
  fresh(colour)
  local mouth_x,_,mouth_z=mouth_of(dragon)
  local frames
  play(150,16,function(frame)
   if foe.dead==0 then
    foe.x,foe.z,foe.clock=mouth_x+cos(dragon.heading)*ahead,mouth_z+sin(dragon.heading)*ahead,0
   end
   if not frames and foe.dead>0 then frames=frame end
   if colour==1 and ahead==5 and frame==12 then game_draw() dump_screen("knight_burning") end
  end)
  text..=" at "..ahead.."m "..(frames and "fell in "..frames or "stood")
  felled=felled or frames
 end
 printh("measure "..breath.name.." on the knight:"..text)
 if breath.wounds>0 and not felled then printh("error: "..breath.name.." did not fell the knight at any range") end
end

local function guarded()
 fresh(1)
 local mouth_x,_,mouth_z=mouth_of(dragon)
 play(60,16,function(frame)
  foe.x,foe.z=mouth_x+cos(dragon.heading)*3.5,mouth_z+sin(dragon.heading)*3.5
  foe.clock=knight.guard_at
  foe.hp=max(foe.hp,1)
 end)
 printh("measure guarding against fire for 60 frames: "..foe.hp.." of "..knight.max_hp.." hp left")
 if foe.dead>0 or foe.hp<=1 then printh("error: the guard did not hold off fire for 60 frames") end
end

local function chilled()
 fresh(4)
 local mouth_x,_,mouth_z=mouth_of(dragon)
 play(3,16,function() foe.x,foe.z=mouth_x+cos(dragon.heading)*3.5,mouth_z+sin(dragon.heading)*3.5 end)
 play(20,16)
 if foe.chill==0 then printh("error: frost did not chill the knight") end
end

local function crushed()
 fresh()
 local leg=dragon.legs[1]
 play(40,2,function()
  if leg.step==1 and foe.dead==0 then foe.x,foe.z=leg.x,leg.z end
 end)
 printh("measure crush: knight "..(foe.dead>0 and "crushed" or "standing"))
 if foe.dead==0 then printh("error: a foot came down on the knight and he stood") end
end

local function worn_down()
 fresh()
 dragon.hp=5
 local restarted
 play(300,0,function(frame)
  if dragon.hp<=0 and not shown then
   shown=true
   game_draw()
   dump_screen("knight_wins")
  end
  if shown and dragon.hp==dragon_hp and not restarted then restarted=frame end
 end)
 printh("measure worn down: restarted at frame "..tostr(restarted))
 if not restarted then printh("error: the scene did not restart after the knight won") end
end

function _update()
 run_frame(function()
  approach()
  for colour=1,#dragon_colours do breathe_on(colour) end
  guarded()
  chilled()
  crushed()
  worn_down()
  printh("ok knight")
  extcmd("shutdown")
 end)
end
