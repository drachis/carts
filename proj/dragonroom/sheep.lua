function reset_sheep()
 flock={}
 for number=1,sheep_count do add(flock,{x=sheep_x+rnd(8),z=sheep_z+rnd(8),heading=rnd(),walk=0}) end
end

function update_sheep(dragon)
 local mouth_x,_,mouth_z=mouth_of(dragon)
 for sheep in all(flock) do
  local scared=dist(sheep.x,sheep.z,dragon.x,dragon.z)<sheep_fear
  sheep.heading=scared and atan2(sheep.x-dragon.x,sheep.z-dragon.z) or sheep.heading+sin(sheep.walk/3)*0.01
  local speed=scared and sheep_run or sheep_graze
  sheep.x=mid(1,sheep.x+cos(sheep.heading)*speed,plane_size-1)
  sheep.z=mid(1,sheep.z+sin(sheep.heading)*speed,plane_size-1)
  sheep.walk+=speed
  if dragon.jaw>0.3 and dist(sheep.x,sheep.z,mouth_x,mouth_z)<sheep_bite then
   dragon.hp=min(dragon_hp,dragon.hp+sheep_heal)
   sfx(lunge_sound)
   sheep.x,sheep.z=sheep_x,sheep_z
  end
 end
end

function add_sheep()
 for sheep in all(flock) do
  add_item(sheep.x,chest_y,sheep.z,function()
   local x,y=project(sheep.x,0,sheep.z)
   spr(78+flr(sheep.walk*3)%2,x-4,y-7,1,1,cos(sheep.heading)<0)
  end,true)
 end
end
