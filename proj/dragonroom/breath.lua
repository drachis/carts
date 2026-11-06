function reset_breath()
 puffs,marks={},{}
end

function fly(thing,drag,gravity)
 thing.vx*=drag
 thing.vz*=drag
 thing.vy-=gravity
 thing.x+=thing.vx
 thing.y+=thing.vy
 thing.z+=thing.vz
end

function add_puff(kind,x,y,z,vx,vy,vz)
 if #puffs>=max_puffs then deli(puffs,1) end
 add(puffs,{kind=kind,x=x,y=y,z=z,vx=vx,vy=vy,vz=vz,life=kind.life,size=kind.size})
end

function update_breath(dragon,breath)
 if dragon.breathing and dragon.jaw>0.5 then
  local x,y,z=mouth_of(dragon)
  if dragon.age%breath_sound_every==0 then sfx(breath.sound,3) end
  for number=1,breath.rate do
   local angle=dragon.heading+(rnd(2)-1)*breath.spread
   local speed=breath.speed*(0.8+rnd(0.4))
   add_puff(breath,x,y,z,
    cos(angle)*speed+cos(dragon.heading)*dragon.speed,
    -speed*(breath.dip+(rnd(2)-1)*breath.spread),
    sin(angle)*speed+sin(dragon.heading)*dragon.speed)
  end
 end
 heat_at={}
 for puff in all(puffs) do
  local kind=puff.kind
  puff.life-=1
  fly(puff,kind.drag,kind.gravity)
  puff.size+=kind.grow
  if puff.y<0 then
   puff.y,puff.vy=0,0
   if kind.mark>0 and not puff.landed and (kind.sticks>0 or rnd()<0.25) then
    add_mark(puff.x,puff.z,kind)
   end
   puff.landed=true
   if kind.sticks>0 then puff.life=0 end
  end
  if not puff.hit and block_at[cell_of(puff.x,puff.y,puff.z)] then
   puff.hit=true
   puff.vx*=-0.2
   puff.vz*=-0.2
   if kind.sticks>0 then puff.life=0 end
  end
  if kind.wounds>0 then
   for back=0,kind.streak*0.5,0.5 do
    local cell=cell_of(puff.x-puff.vx*back,puff.y,puff.z-puff.vz*back)
    heat_at[cell]=(heat_at[cell] or 0)+kind.wounds
   end
  end
  if puff.life<=0 then del(puffs,puff) end
 end
 for mark in all(marks) do
  mark.life-=1
  if mark.life<=0 then del(marks,mark) end
 end
end

function add_mark(x,z,kind)
 if x<0 or z<0 or x>plane_size or z>plane_size then return end
 if #marks>=max_marks then deli(marks,1) end
 add(marks,{x=x,z=z,colour=kind.mark,life=mark_life,
  size=kind.mark_size*(0.6+rnd(0.8))})
end

function draw_puffs(near)
 local middle=depth_of(dragon.x,chest_y,dragon.z)
 for puff in all(puffs) do
  if (depth_of(puff.x,puff.y,puff.z)>middle or puff.kind.above>0)==near then
   local kind=puff.kind
   local x,y=project(puff.x,puff.y,puff.z)
   local age=1-puff.life/kind.life
   local colour=kind["colour"..min(4,flr(age*4)+1)]
   if kind.streak>0 then
    local tail_x,tail_y=project(puff.x-puff.vx*0.75,puff.y-puff.vy*0.75,puff.z-puff.vz*0.75)
    local mid_x,mid_y=(x+tail_x)/2+rnd(4)-2,(y+tail_y)/2+rnd(4)-2
    line(tail_x,tail_y,mid_x,mid_y,colour)
    line(x,y,colour)
   else
    if kind.cloud>0 then fillp(age<0.5 and 0x5a5a.8 or 0x7d7d.8) end
    circfill(x,y,puff.size*pixels_per_metre,colour)
    fillp()
   end
  end
 end
end
