function reset_building()
 building.hp,building.burning,building.fallen=building.max_hp,false,0
end

function building_axes()
 return cos(building.turn),sin(building.turn)
end

function to_building(x,z)
 local across,along=building_axes()
 local dx,dz=x-building.x,z-building.z
 return dx*across+dz*along,dz*across-dx*along
end

function from_building(u,y,v)
 local across,along=building_axes()
 return building.x+u*across-v*along,y,building.z+u*along+v*across
end

function building_heights()
 local share=building.fallen/building.fall_frames
 local wall=building.wall+(building.ruin_wall-building.wall)*share
 return wall,wall+(building.ridge-building.wall)*(1-share)
end

function inside_building(x,y,z,pad)
 local u,v=to_building(x,z)
 local _,ridge=building_heights()
 pad=pad or 0
 return abs(u)<building.width/2+pad and abs(v)<building.depth/2+pad and y<ridge
end

function push_out_of_building(dragon)
 if building.hp<=0 or not inside_building(dragon.x,0,dragon.z,building_pad) then return end
 local u,v=to_building(dragon.x,dragon.z)
 local reach_u,reach_v=building.width/2+building_pad,building.depth/2+building_pad
 if reach_u-abs(u)<reach_v-abs(v) then u=sgn(u)*reach_u else v=sgn(v)*reach_v end
 dragon.x,_,dragon.z=from_building(u,0,v)
end

function harm_building(kind)
 if building.hp<=0 then return end
 building.hp-=kind.harms
 if kind.ignites>0 then building.burning=true end
 if kind.douses>0 then building.burning=false end
end

function update_building()
 local wall,ridge=building_heights()
 if building.burning and building.hp>0 then
  building.hp-=building.burn_rate
  for number=1,3 do
   local x,y,z=from_building((rnd()-0.5)*building.width,ridge-rnd(ridge-wall),(rnd()-0.5)*building.depth*0.6)
   add_puff(breaths.flame,x,y,z,0,0.1,0)
  end
 end
 if building.hp<=0 then
  if building.fallen==0 then sfx(collapse_sound) end
  building.fallen=min(building.fallen+1,building.fall_frames)
 end
 if (building.burning or building.hp<=0) and rnd()<0.3 then
  local x,y,z=from_building((rnd()-0.5)*building.width,ridge,(rnd()-0.5)*building.depth)
  add_puff(breaths.smoke,x,y,z,0,0.06,0)
 end
end

function fill_polygon(points,colour)
 local top,bottom=128,-1
 for point in all(points) do top,bottom=min(top,point[2]),max(bottom,point[2]) end
 for y=max(ceil(top),0),min(bottom,127) do
  local left,right=999,-999
  for at=1,#points do
   local a,b=points[at],points[at%#points+1]
   if (a[2]<=y)!=(b[2]<=y) then
    local x=a[1]+(y-a[2])*(b[1]-a[1])/(b[2]-a[2])
    left,right=min(left,x),max(right,x)
   end
  end
  if left<=right then rectfill(left,y,right,y,colour) end
 end
 for at=1,#points do
  local a,b=points[at],points[at%#points+1]
  line(a[1],a[2],b[1],b[2],0)
 end
end

function building_face(corners,colour,normal_u,normal_y,normal_v)
 local across,along=building_axes()
 local toward_camera=(normal_u*along+normal_v*across)*height_squash+normal_y*depth_squash
 if toward_camera<=0 then return end
 local points={}
 for corner in all(corners) do add(points,{project(from_building(unpack(corner)))}) end
 fill_polygon(points,colour)
 return true
end

function add_building()
 add_item(building.x,chest_y,building.z,function()
  local wall,ridge=building_heights()
  local half_u,half_v=building.width/2,building.depth/2
  local ruined,charred=building.fallen>=building.fall_frames,building.hp<building.max_hp/3
  local plaster,shade,thatch=charred and 5 or 6,charred and 0 or 13,charred and 5 or 4
  if building.fallen>0 then
   building_face({{-half_u,0,-half_v},{half_u,0,-half_v},{half_u,0,half_v},{-half_u,0,half_v}},5,0,1,0)
  end
  for side=-1,1,2 do
   local u,v=half_u*side,half_v*side
   if building_face({{-half_u,0,v},{half_u,0,v},{half_u,wall,v},{-half_u,wall,v}},plaster,0,0,side)
    and not ruined then
    for window=-1,1,2 do
     local left=window*1.3-0.35
     local glow=building.burning and (building.hp+window)%4<2 and 10 or 9
     building_face({{left,1.3,v},{left+0.7,1.3,v},{left+0.7,2.1,v},{left,2.1,v}},
      building.burning and glow or 1,0,0,side)
    end
    if side>0 then
     building_face({{-0.45,0,v},{0.45,0,v},{0.45,1.9,v},{-0.45,1.9,v}},4,0,0,1)
    end
   end
   local gable={{u,0,-half_v},{u,0,half_v},{u,wall,half_v}}
   if not ruined then add(gable,{u,ridge,0}) end
   add(gable,{u,wall,-half_v})
   building_face(gable,shade,side,0,0)
   if not ruined then
    building_face({{-half_u,wall,v},{half_u,wall,v},{half_u,ridge,0},{-half_u,ridge,0}},
     thatch,0,half_v,(building.ridge-building.wall)*side)
   end
  end
 end,true)
end
