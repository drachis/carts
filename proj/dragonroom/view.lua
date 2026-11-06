function new_view(dragon)
 return {x=dragon.x,z=dragon.z,look_x=0,look_z=0}
end

function update_view(view,dragon)
 local lead=camera_lookahead*dragon.speed/walk_max
 view.look_x+=(cos(dragon.heading)*lead-view.look_x)*camera_lookahead_speed
 view.look_z+=(sin(dragon.heading)*lead-view.look_z)*camera_lookahead_speed
 view.x+=(dragon.x+view.look_x-view.x)*camera_speed_change
 view.z+=(dragon.z+view.look_z-view.z)*camera_speed_change
end

function project(x,y,z)
 return 64+(x-view.x)*pixels_per_metre+shake_x,
  view_y+((z-view.z)*depth_squash-y*height_squash)*pixels_per_metre
end

function depth_of(x,y,z)
 return z*height_squash+y*depth_squash
end

function draw_plane()
 local left,top=project(0,0,0)
 local right,bottom=project(plane_size,0,plane_size)
 rectfill(left,bottom,right,bottom+5,4)
 rectfill(left,top,right,bottom,15)
 for metre=0,plane_size do
  local x=left+metre*pixels_per_metre
  local y=top+metre*pixels_per_metre*depth_squash
  if metre%5>0 then fillp(0x5f5f.8) end
  line(x,top,x,bottom,4)
  line(left,y,right,y,4)
  fillp()
 end
end

function draw_marks()
 for mark in all(marks) do
  local x,y=project(mark.x,0,mark.z)
  local width=mark.size*pixels_per_metre*min(1,mark.life/60)
  if mark.life<120 then fillp(0x5a5a.8) end
  ovalfill(x-width,y-width*depth_squash,x+width,y+width*depth_squash,mark.colour)
  fillp()
 end
end

function insert_sorted(list,thing,x,y,z)
 thing.depth=depth_of(x,y,z)
 local at=#list+1
 while at>1 and list[at-1].depth>thing.depth do at-=1 end
 add(list,thing,at)
end

function add_item(x,y,z,draw,plain)
 insert_sorted(items,{draw=draw,plain=plain},x,y,z)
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
