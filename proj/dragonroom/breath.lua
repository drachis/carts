function reset_breath()
 puffs,marks={},{}
end

function update_breath(dragon,breath)
 if dragon.breathing and dragon.jaw>0.5 then
  local x,y,z=mouth_of(dragon)
  if dragon.age%breath_sound_every==0 then sfx(breath.sound,3) end
  for number=1,breath.rate do
   local angle=dragon.heading+(rnd(2)-1)*breath.spread
   local speed=breath.speed*(0.8+rnd(0.4))
   if #puffs>=max_puffs then deli(puffs,1) end
   add(puffs,{x=x,y=y,z=z,life=breath.life,size=breath.size,
    vx=cos(angle)*speed+cos(dragon.heading)*dragon.speed,
    vy=-speed*(breath.dip+(rnd(2)-1)*breath.spread),
    vz=sin(angle)*speed+sin(dragon.heading)*dragon.speed})
  end
 end
 for puff in all(puffs) do
  puff.life-=1
  puff.vx*=breath.drag
  puff.vz*=breath.drag
  puff.vy-=breath.gravity
  puff.x+=puff.vx
  puff.y+=puff.vy
  puff.z+=puff.vz
  puff.size+=breath.grow
  if puff.y<0 then
   puff.y,puff.vy=0,0
   if breath.mark>0 and not puff.landed and (breath.sticks>0 or rnd()<0.25) then
    add_mark(puff.x,puff.z,breath)
   end
   puff.landed=true
   if breath.sticks>0 then puff.life=0 end
  end
  if puff.life<=0 then del(puffs,puff) end
 end
 for mark in all(marks) do
  mark.life-=1
  if mark.life<=0 then del(marks,mark) end
 end
end

function add_mark(x,z,breath)
 if x<0 or z<0 or x>plane_size or z>plane_size then return end
 if #marks>=max_marks then deli(marks,1) end
 add(marks,{x=x,z=z,colour=breath.mark,life=mark_life,
  size=breath.mark_size*(0.6+rnd(0.8))})
end

function draw_puffs(breath,near)
 local middle=depth_of(dragon.x,chest_y,dragon.z)
 for puff in all(puffs) do
  if (depth_of(puff.x,puff.y,puff.z)>middle)==near then
   local x,y=project(puff.x,puff.y,puff.z)
   local age=1-puff.life/breath.life
   local colour=breath["colour"..min(4,flr(age*4)+1)]
   if breath.streak>0 then
    local tail_x,tail_y=project(puff.x-puff.vx*0.75,puff.y-puff.vy*0.75,puff.z-puff.vz*0.75)
    local mid_x,mid_y=(x+tail_x)/2+rnd(4)-2,(y+tail_y)/2+rnd(4)-2
    line(tail_x,tail_y,mid_x,mid_y,colour)
    line(x,y,colour)
   else
    if breath.cloud>0 then fillp(age<0.5 and 0x5a5a.8 or 0x7d7d.8) end
    circfill(x,y,puff.size*pixels_per_metre,colour)
    fillp()
   end
  end
 end
end
