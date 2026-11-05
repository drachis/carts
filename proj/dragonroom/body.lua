function insert_sorted(list,thing,x,y,z)
 thing.depth=depth_of(x,y,z)
 local at=#list+1
 while at>1 and list[at-1].depth>thing.depth do at-=1 end
 add(list,thing,at)
end

function add_item(x,y,z,draw,plain)
 insert_sorted(items,{draw=draw,plain=plain},x,y,z)
end

function add_part(x,y,z,outline,fill)
 insert_sorted(parts,{outline=outline,fill=fill},x,y,z)
end

function no_outline() end

function add_group(x,z)
 local group=parts
 add_item(x,chest_y,z,function()
  for part in all(group) do part.outline() end
  for part in all(group) do part.fill() end
 end)
 parts={}
end

function add_sphere(x,y,z,radius,chin)
 local sx,sy=project(x,y,z)
 local size=radius*pixels_per_metre
 add_part(x,y,z,function()
  circfill(sx,sy,size+1,2)
 end,function()
  circfill(sx,sy,size,8)
  circfill(sx-size*0.3,sy-size*0.4,size*0.3,14)
  if chin then circfill(sx,sy+size*0.5,size*0.45,9) end
 end)
end

function limb_pass(x0,y0,x1,y1,from_radius,to_radius,pass,first)
 local steps=max(abs(x1-x0),abs(y1-y0))\2+1
 for step=flr((first or 0)*steps),steps do
  local share=step/steps
  local radius=from_radius+(to_radius-from_radius)*share
  local x,y=x0+(x1-x0)*share,y0+(y1-y0)*share
  if pass<2 then
   circfill(x,y,radius-pass,pass==0 and 2 or 8)
  elseif pass==2 then
   circfill(x-radius*0.2,y-radius*0.5,radius*0.3,14)
  else
   circfill(x+radius*0.1,y+radius*0.58,radius*0.3,9)
  end
 end
end

function add_chain(points,joined)
 for at=1,#points-1 do
  local from,to=points[at],points[at+1]
  local x0,y0=project(unpack(from))
  local x1,y1=project(unpack(to))
  local radius,end_radius=from[4]*pixels_per_metre,to[4]*pixels_per_metre
  add_part((from[1]+to[1])/2,(from[2]+to[2])/2,(from[3]+to[3])/2,function()
   limb_pass(x0,y0,x1,y1,radius,end_radius,0,at==1 and joined)
   line(x0,y0-radius,x0+1,y0-radius-4,2)
  end,function()
   for pass=1,3 do limb_pass(x0,y0,x1,y1,radius,end_radius,pass) end
  end)
 end
end

function add_leg(dragon,leg)
 local x,y,z,heading=anchor_of(dragon,leg)
 local knee_x,knee_y,knee_z=knee_of(dragon,leg)
 add_item(leg.x,chest_y,leg.z,function()
  local hip_x,hip_y=project(x,y,z)
  local joint_x,joint_y=project(knee_x,knee_y,knee_z)
  local foot_x,foot_y=project(leg.x,leg.lift,leg.z)
  for pass=0,1 do
   limb_pass(hip_x,hip_y,joint_x,joint_y,4,2.5,pass)
   limb_pass(joint_x,joint_y,foot_x,foot_y,2.5,1.5,pass)
  end
  for toe=-1,1 do
   local toe_x,toe_y=project(leg.x+cos(heading+toe*0.08)*0.5,leg.lift,
    leg.z+sin(heading+toe*0.08)*0.5)
   line(foot_x,foot_y,toe_x,toe_y,14)
  end
 end)
end

function add_wing(dragon,side)
 local heading,open=dragon.heading,dragon.wings
 local forward_x,forward_z=cos(heading),sin(heading)
 local out_x,out_z=-forward_z*side,forward_x*side
 local root_x,root_y,root_z=dragon.x+out_x*0.45,chest_y+0.85+dragon.bob,dragon.z+out_z*0.45
 local points,middle_x,middle_y,middle_z={},root_x,root_y,root_z
 for at=1,#wing_open,3 do
  local mix=function(n) return wing_folded[at+n]+(wing_open[at+n]-wing_folded[at+n])*open end
  local ahead,out=mix(0),mix(1)
  local up=mix(2)+sin(dragon.flap)*flap_height*open*out/4.6
  local point={root_x+forward_x*ahead+out_x*out,root_y+up,root_z+forward_z*ahead+out_z*out}
  add(points,point)
  middle_x+=point[1]
  middle_y+=point[2]
  middle_z+=point[3]
 end
 local count=#points+1
 add_item(middle_x/count,middle_y/count,middle_z/count,function()
  local sx,sy=project(root_x,root_y,root_z)
  local screen={}
  for point in all(points) do add(screen,{project(unpack(point))}) end
  for at=1,#screen-1 do
   local from,to=screen[at],screen[at+1]
   local steps=max(abs(to[1]-from[1]),abs(to[2]-from[2]))
   for share=0,1,1/max(steps,1) do
    line(sx,sy,from[1]+(to[1]-from[1])*share,from[2]+(to[2]-from[2])*share,9)
   end
  end
  local wrist_x,wrist_y=unpack(screen[1])
  line(sx,sy,wrist_x,wrist_y,2)
  line(sx,sy+1,wrist_x,wrist_y+1,2)
  for at=2,4 do line(wrist_x,wrist_y,screen[at][1],screen[at][2],2) end
 end)
end

function add_head(dragon)
 local x,y,z=head_of(dragon)
 local forward_x,forward_z=cos(dragon.heading),sin(dragon.heading)
 local out_x,out_z=-forward_z,forward_x
 add_sphere(x,y,z,head_r)
 add_sphere(x+forward_x*0.55,y-0.1,z+forward_z*0.55,0.33)
 add_sphere(x+forward_x*0.45,y-0.32-dragon.jaw*0.3,z+forward_z*0.45,0.24,true)
 for side=-1,1,2 do
  local horn_x,horn_z=x-forward_x*0.2+out_x*side*0.22,z-forward_z*0.2+out_z*side*0.22
  local tip_x,tip_z=x-forward_x*0.85+out_x*side*0.35,z-forward_z*0.85+out_z*side*0.35
  local hx,hy=project(horn_x,y+0.35,horn_z)
  local tx,ty=project(tip_x,y+0.75,tip_z)
  add_part(tip_x,y+0.6,tip_z,no_outline,function()
   line(hx,hy,tx,ty,2)
   line(hx+1,hy,tx,ty,2)
  end)
  local eye_x,eye_z=x+forward_x*0.28+out_x*side*0.3,z+forward_z*0.28+out_z*side*0.3
  if eye_z>z-0.1 then
   local ex,ey=project(eye_x,y+0.12,eye_z)
   add_part(eye_x,y+0.15,eye_z+0.3,no_outline,function() pset(ex,ey,10) end)
  end
 end
end

function draw_items(colours)
 for item in all(items) do
  pal()
  if not item.plain then
   pal{[2]=colours.dark,[8]=colours.main,[14]=colours.light,[9]=colours.belly}
   if dragon.hurt>0 then pal{[2]=7,[8]=7,[14]=7,[9]=7} end
  end
  item.draw()
 end
 pal()
end

function add_dragon(dragon)
 local chest_x,chest_z,top=dragon.x,dragon.z,chest_y+dragon.bob
 local hips=dragon.spine[1]
 local forward_x,forward_z=cos(dragon.heading),sin(dragon.heading)
 parts={}
 local middle_x,middle_z=(chest_x+hips.x)/2,(chest_z+hips.z)/2
 local hips_point={hips.x,hips_y+dragon.bob,hips.z,hips_r}
 add_chain{{chest_x,top,chest_z,chest_r},{middle_x,(top+hips_y)/2,middle_z,belly_r},hips_point}
 add_group(middle_x,middle_z)
 local tail={hips_point}
 for number=2,#dragon.spine do
  local node,share=dragon.spine[number],(number-1)/tail_nodes
  add(tail,{node.x,hips_y+dragon.bob+(0.45-hips_y)*share,node.z,tail_r*tail_shrink^(number-1)})
 end
 add_chain(tail,0.5)
 local tail_middle=dragon.spine[4]
 add_group(tail_middle.x,tail_middle.z)
 local head_x,head_y,head_z=head_of(dragon)
 local base_x,base_y,base_z=chest_x+forward_x*0.5,top+0.4,chest_z+forward_z*0.5
 local neck={{base_x,base_y,base_z,0.8}}
 for number=1,neck_nodes do
  local share=number/neck_nodes
  add(neck,{base_x+(head_x-forward_x*0.3-base_x)*share,
   base_y+(head_y-0.1-base_y)*sqrt(share),
   base_z+(head_z-forward_z*0.3-base_z)*share,0.8-0.42*share})
 end
 add_chain(neck,0.5)
 add_head(dragon)
 add_group(neck[3][1],neck[3][3])
 for leg in all(dragon.legs) do add_leg(dragon,leg) end
 add_wing(dragon,1)
 add_wing(dragon,-1)
 fillp(0x5a5a.8)
 for spot in all{{chest_x,chest_z},{hips.x,hips.z}} do
  local sx,sy=project(spot[1],0,spot[2])
  ovalfill(sx-11,sy-6,sx+11,sy+6,4)
 end
 fillp()
end
