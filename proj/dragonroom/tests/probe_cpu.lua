function sfx() end
local n=0
function btn() return 18 end
btnp=btn
local game_draw=_draw
function _draw() end
function _update()
 run_frame(function()
  if n==0 then set_colour(1) start_play() menu_held=0 end
  n+=1
  local a=stat(1)
  dragon.breathing=true
  update_dragon(dragon,18)
  local b=stat(1)
  update_breath(dragon,breath)
  local c=stat(1)
  update_blocks(dragon)
  local d=stat(1)
  update_swarm(dragon)
  local e=stat(1)
  cls(1) shake_x=0
  local t0=stat(1)
  draw_plane() draw_marks()
  local t1=stat(1)
  items={} add_dragon(dragon)
  local t2=stat(1)
  add_blocks() add_soldiers()
  local t3=stat(1)
  draw_puffs(false) draw_items(colours) draw_puffs(true)
  local f=stat(1)
  if n%50==0 then printh('measure draw: plane '..flr((t1-t0)*100)..' dragon parts '..flr((t2-t1)*100)..' gather '..flr((t3-t2)*100)..' items+puffs '..flr((f-t3)*100)..' items '..#items..' puffs '..#puffs..' marks '..#marks) end
  worst=worst or {0,0,0,0,0}
  for i,v in ipairs{b-a,c-b,d-c,e-d,f-e} do if v>worst[i] then worst[i]=v printh("measure frame "..n.." part "..i.." "..flr(v*100).."%") end end
  if n==300 then printh("ok probe") extcmd("shutdown") end
 end)
end
