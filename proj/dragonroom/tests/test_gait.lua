function sfx() end
music=sfx

local walks={
 {"straight",2,120},{"stop",0,45},{"turn back",1,100},{"diagonal",6,100},
 {"pivot",4,20},{"stop",0,60},{"turn round",9,200},{"stop",0,60},
 {"dash",34,60},{"dash turn",40,40},{"stop",0,45},{"lunge",32,3},{"after lunge",0,40},
}

local function check_walk(name,input,frames)
 local slips,stretch,both,steps,lowest,highest=0,0,0,0,99,0
 if name=="dash" or name=="lunge" then start_play() end
 local start_x,start_z=dragon.x,dragon.z
 for frame=1,frames do
  local before={}
  for leg in all(dragon.legs) do add(before,{leg.x,leg.z,leg.step}) end
  update_dragon(dragon,input)
  local lifted={0,0}
  for number,leg in ipairs(dragon.legs) do
   local was=before[number]
   if was[3]==0 and leg.step==0 and (leg.x!=was[1] or leg.z!=was[2]) then slips+=1 end
   if was[3]==0 and leg.step>0 then steps+=1 end
   if leg.step>0 then lifted[leg.group]+=1 end
   local _,_,_,length=knee_of(dragon,leg)
   stretch=max(stretch,length/(2*leg_bone))
   lowest=min(lowest,length/(2*leg_bone))
  end
  if lifted[1]>0 and lifted[2]>0 then both+=1 end
  local _,head_y=head_of(dragon)
  highest=max(highest,head_y+head_r)
  if dragon.x<plane_margin or dragon.x>plane_size-plane_margin
   or dragon.z<plane_margin or dragon.z>plane_size-plane_margin then
   printh("error: "..name.." left the plane at "..dragon.x..","..dragon.z)
  end
 end
 local travelled=dist(start_x,start_z,dragon.x,dragon.z)
 printh("measure "..name..": travelled "..flr(travelled*10)/10 .."m, "..steps.." foot lifts, leg reach "
  ..flr(lowest*100).."% to "..flr(stretch*100).."%, head top "..flr(highest*100)/100 .."m")
 if slips>0 then printh("error: "..name..": planted feet slid "..slips.." times") end
 if both>0 then printh("error: "..name..": both pairs of feet off the ground for "..both.." frames") end
 if stretch>1 then printh("error: "..name..": a leg was stretched to "..stretch.." of its length") end
 if name=="straight" and steps<8 then printh("error: straight walk took only "..steps.." foot lifts") end
 if name=="after lunge" and travelled<2 then printh("error: the lunge carried the dragon only "..travelled.."m") end
 if name=="stop" then
  for leg in all(dragon.legs) do
   local rest_x,rest_z=rest_of(dragon,leg)
   if leg.step>0 or dist(leg.x,leg.z,rest_x,rest_z)>settle_dist then
    printh("error: after stopping a foot is "..dist(leg.x,leg.z,rest_x,rest_z).."m from its rest")
   end
  end
 end
end

function _update()
 run_frame(function()
  set_colour(1)
  start_play()
  for walk in all(walks) do check_walk(unpack(walk)) end
  local _,head_y=head_of(dragon)
  if abs(head_y+head_r-5)>0.15 then
   printh("error: standing, the dragon is "..head_y+head_r.."m tall, not 5")
  end
  printh("ok gait")
  extcmd("shutdown")
 end)
end
