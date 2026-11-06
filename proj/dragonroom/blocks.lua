function cell_of(x,y,z)
 return flr(x)+flr(z)*64+flr(y/2.2)*4096
end

function turn_point(x,z,turn,u,v)
 return x+u*cos(turn)-v*sin(turn),z+u*sin(turn)+v*cos(turn)
end

function reset_blocks()
 blocks,relayout={},true
 for building in all(buildings) do
  for part in all(split(building.layout,"/")) do
   local u,v,y,w,d,h=unpack(split(part,":"))
   local x,z=turn_point(building.x,building.z,building.turn,u,v)
   add_block(materials[building.material],x,y,z,w,d,h,building.turn)
  end
 end
end

function add_block(kind,x,y,z,w,d,h,turn,debris)
 if #blocks>=max_blocks then
  for block in all(blocks) do
   if block.debris then del(blocks,block) break end
  end
 end
 local block=parse_record("vx=0,vy=0,vz=0,spin=0,fire=0,awake=0",",",
  {kind=kind,x=x,y=y,z=z,w=w,d=d,h=h,turn=turn,debris=debris,hp=kind.hp*w*d*h})
 block.radius,block.quarter,block.chip=max(w,d)/2,block.hp/4,block.hp*0.75
 return add(blocks,block)
end

function knock_block(block,vx,vy,vz)
 block.moving,block.vx,block.vy,block.vz=true,vx,vy,vz
 block.spin=rnd(0.04)-0.02
 wake_near(block)
end

function wake_near(block)
 relayout=true
 for other in all(blocks) do
  if dist(block.x,block.z,other.x,other.z)<block.radius+other.radius+1 then other.awake=block_awake end
 end
end

function shatter(block)
 del(blocks,block)
 wake_near(block)
 sfx(collapse_sound)
 for piece=1,block.kind.pieces do chip(block) end
 add_puff(breaths.smoke,block.x,block.y+block.h,block.z,0,0.06,0)
end

function chip(block)
 local kind=block.kind
 local size=kind.piece_size
 local long=kind.burns>0 and max(block.w,block.h)*0.7 or size
 local bit=add_block(kind,block.x+rnd(block.w)-block.w/2,block.y+rnd(block.h),block.z+rnd(block.d)-block.d/2,
  long,size,size,rnd(),true)
 bit.charred=block.fire>0 or block.charred
 knock_block(bit,block.vx+rnd(0.2)-0.1,block.vy+rnd(0.15),block.vz+rnd(0.2)-0.1)
end

function floor_under(block)
 local floor=0
 for other in all(blocks) do
  if other!=block and not other.moving and other.y+other.h<=block.y+0.3
   and dist(block.x,block.z,other.x,other.z)<(block.radius+other.radius)*0.6 then
   floor=max(floor,other.y+other.h)
  end
 end
 return floor
end

function update_blocks(dragon)
 local body=body_of(dragon)
 local charging=dragon.speed>swarm_knock_speed and dragon.hop<=0
 if relayout then
  block_at,relayout={}
  for block in all(blocks) do
   if not block.moving then
   local long=max(block.w,block.d)
   for share=-0.4,0.4,0.8/max(1,long) do
    local x,z=turn_point(block.x,block.z,block.turn,block.w>=block.d and share*long or 0,block.d>block.w and share*long or 0)
    for y=block.y,block.y+block.h,2.2 do block_at[cell_of(x,y,z)]=block end
   end
  end
  end
 end
 for number,block in ipairs(blocks) do
  local kind=block.kind
  local heat=heat_at[cell_of(block.x,block.y+block.h/2,block.z)]
  if block.awake<=0 and (number+dragon.age)%block_wake==0 and (heat
   or dist(block.x,block.z,dragon.x,dragon.z)<block.radius+5) then
   block.awake=block_awake
  end
  if block.awake>0 or block.moving or block.fire>0 then
  block.awake-=1
  if heat then
   local hits=heat/breath.wounds
   block.hp-=hits*breath.harms*(kind.burns>0 and 1 or breath.melts)
   if breath.ignites>0 and kind.burns>0 then block.fire=1 end
   if breath.douses>0 then block.fire=0 end
  end
  if kind.burns==0 and not block.debris and block.hp<block.chip then
   block.chip-=block.quarter
   chip(block)
  end
  if block.fire>0 then
   block.hp-=kind.burn_rate
   if rnd()<0.4 then add_puff(breaths.flame,block.x+rnd(block.w)-block.w/2,block.y+block.h,block.z,0,0.1,0) end
   for other in all(blocks) do
    if other.kind.burns>0 and other.fire==0 and dist(block.x,block.z,other.x,other.z)<block.radius+other.radius+0.3
     and abs(other.y-block.y)<block.h+0.5 and rnd()<kind.spread then
     other.fire=1
    end
   end
  end
  if block.hp<=0 then
   if block.debris then del(blocks,block) else shatter(block) end
  elseif block.moving then
   fly(block,1,swarm_gravity)
   block.turn+=block.spin
   local floor=floor_under(block)
   if block.y<=floor then
    local fall=-block.vy
    block.y,block.vy=floor,0
    block.vx*=0.6
    block.vz*=0.6
    block.spin*=0.5
    if not block.debris and fall+abs(block.vx)+abs(block.vz)>kind.break_speed then
     shatter(block)
    elseif abs(block.vx)+abs(block.vz)<0.02 then
     block.moving,relayout=false,true
    end
   end
   if abs(block.vx)+abs(block.vz)>0.1 then
    for soldier in all(soldiers) do
     if soldier.state and soldier.state!="dead" and dist(soldier.x,soldier.z,block.x,block.z)<block.radius+0.3 then
      throw_soldier(soldier,block.vx,block.vz)
     end
    end
   end
  elseif block.y>0.05 and floor_under(block)<block.y-0.05 then
   knock_block(block,rnd(0.06)-0.03,0,rnd(0.06)-0.03)
  end
  if block.y<2.5 and not block.debris then
   for part in all(body) do
    local px,pz,radius=unpack(part)
    local distance=dist(block.x,block.z,px,pz)
    local reach=block.radius+radius
    if distance<reach then
     local away=max(distance,0.01)
     local away_x,away_z=(px-block.x)/away,(pz-block.z)/away
     if charging then
      local push=dragon.speed*block_throw/kind.mass
      knock_block(block,cos(dragon.heading)*push-away_x*0.05,push*0.4,sin(dragon.heading)*push-away_z*0.05)
      dragon.speed*=max(0,1-kind.mass*block_drag)
      impact(kind.mass)
      if dragon.speed>kind.break_speed then shatter(block) end
     elseif part==body[1] then
      dragon.x+=away_x*(reach-distance)
      dragon.z+=away_z*(reach-distance)
      dragon.speed,dragon.run=0,0
     end
    end
   end
  end
  end
 end
end

function fill_face(a,b,d,colour)
 local ax,ay=unpack(a)
 local ex,ey,fx,fy=b[1]-ax,b[2]-ay,d[1]-ax,d[2]-ay
 if max(abs(ex),abs(ey))<max(abs(fx),abs(fy)) then ex,ey,fx,fy=fx,fy,ex,ey end
 local steps=max(1,max(abs(fx),abs(fy)))
 for step=0,steps do
  local x,y=ax+fx*step/steps,ay+fy*step/steps
  line(x,y,x+ex,y+ey,colour)
 end
 line(ax,ay,ax+ex,ay+ey,0)
 line(ax+ex+fx,ay+ey+fy)
 line(ax+fx,ay+fy)
 line(ax,ay)
end

function add_blocks()
 for block in all(blocks) do
  local x=project(block.x,0,block.z)
  if abs(x-64)<64+block.radius*pixels_per_metre then
   add_item(block.x,chest_y+block.y*0.05,block.z,function() draw_block(block) end,true)
  end
 end
end

function draw_block(block)
 local kind,turn=block.kind,block.turn
 local lit,shade,top=kind.lit,kind.shade,kind.top
 if kind.burns>0 and (block.charred or block.hp<block.quarter*4/3) then lit,shade,top=5,0,5 end
 if block.fire>0 and rnd()<0.5 then top=8+flr(rnd(3)) end
 local half_w,half_d,low,high=block.w/2,block.d/2,block.y,block.y+block.h
 local function corner(u,v,y)
  local x,z=turn_point(block.x,block.z,turn,u,v)
  return {project(x,y,z)}
 end
 for side=0,3 do
  local angle=turn+side/4
  local normal_x,normal_z=cos(angle),sin(angle)
  if normal_z>0 then
   local reach,across=side%2==0 and half_w or half_d,side%2==0 and half_d or half_w
   local function edge(s,y)
    local u,v=reach,s*across
    if side%2==1 then u,v=-v,u end
    if side>=2 then u,v=-u,-v end
    return corner(u,v,y)
   end
   fill_face(edge(-1,low),edge(1,low),edge(-1,high),normal_x<0 and lit or shade)
  end
 end
 fill_face(corner(-half_w,-half_d,high),corner(half_w,-half_d,high),corner(-half_w,half_d,high),top)
end
