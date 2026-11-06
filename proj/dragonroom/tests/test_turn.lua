function sfx() end
music=sfx

local n,held,bends=0,0,{}
local game_update,game_draw=_update,_draw
function btn() return held end
btnp=btn

local plan={{4,25},{1,60},{2,30},{0,40},{8,30}}

local function joint_bends()
 local points={{dragon.x+cos(dragon.heading),dragon.z+sin(dragon.heading)},{dragon.x,dragon.z}}
 for node in all(dragon.spine) do add(points,{node.x,node.z}) end
 for at=2,#points-1 do
  local a,b,c=points[at-1],points[at],points[at+1]
  local turn=(atan2(b[1]-c[1],b[2]-c[2])-atan2(a[1]-b[1],a[2]-b[2])+0.5)%1-0.5
  bends[at-1]=max(bends[at-1] or 0,abs(turn)*360)
 end
end

function _draw() end

function turn_frame()
 n+=1
 local time,input=n,0
 for step in all(plan) do
  if time>0 and time<=step[2] then input=step[1] end
  time-=step[2]
 end
 held=input
 game_update()
 joint_bends()
 if n==200 then
  local text="measure worst bend at each joint, hips first (degrees):"
  for bend in all(bends) do text..=" "..flr(bend) end
  printh(text)
  if bends[2]>=bends[#bends] then
   printh("error: the tail's first joint bent as much as its tip")
  end
  local heading=dragon.heading
  for frame=1,40 do update_dragon(dragon,18) end
  printh("measure twist: aim "..dragon.aim.." heading moved "..dragon.heading-heading)
  if dragon.heading!=heading or dragon.aim>-twist_max+0.01 then printh("error: breathing with right held did not twist the neck alone") end
  for frame=1,60 do update_dragon(dragon,0) end
  if abs(dragon.aim)>0.01 then printh("error: the neck did not come back to centre: "..dragon.aim) end
  printh("ok turn")
  extcmd("shutdown")
 end
end

function _update()
 if n==0 then
  set_colour(1)
  start_play()
 end
 run_frame(turn_frame)
end
