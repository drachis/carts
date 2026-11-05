function reset_swarm()
 soldiers={}
 for number=1,swarm.count do
  local soldier={slot=number/swarm.count}
  add(soldiers,soldier)
  spawn_soldier(soldier)
 end
end

function spawn_soldier(soldier)
 local edge,along=flr(rnd(4)),rnd(plane_size)
 soldier.x,soldier.z=({along,along,0.5,plane_size-0.5})[edge+1],({0.5,plane_size-0.5,along,along})[edge+1]
 soldier.y,soldier.vy,soldier.hp,soldier.state,soldier.chill,soldier.walk,soldier.swing=0,0,swarm.hp,"march",0,0,0
 soldier.clock=flr(rnd(swarm.strike_every))
end

function throw_soldier(soldier,vx,vz)
 soldier.state,soldier.vx,soldier.vz=nil,vx,vz
 soldier.vy=swarm.lift+sqrt(vx*vx+vz*vz)*0.5
 soldier.spin,soldier.spin_speed=0,rnd(0.1)-0.05
 sfx(scream_sound)
end

function fell_soldier(soldier,burnt)
 soldier.state,soldier.clock,soldier.burnt="dead",swarm.corpse_frames,burnt
end

function crush_swarm(leg)
 for soldier in all(soldiers) do
  if soldier.state!="dead" and dist(soldier.x,soldier.z,leg.x,leg.z)<swarm.crush then
   fell_soldier(soldier)
   impact(1)
  end
 end
end

function hurt_dragon(dragon,amount)
 dragon.hp=max(dragon.hp-amount,0)
 dragon.hurt=4
 sfx(hit_sound)
end

function update_swarm(dragon)
 local hips=dragon.spine[1]
 local head_x,_,head_z=head_of(dragon)
 local body={{dragon.x,dragon.z,chest_r},{head_x,head_z,head_r+0.3},{hips.x,hips.z,hips_r}}
 local charging=dragon.speed>swarm.knock_speed
 for soldier in all(soldiers) do
  local state=soldier.state
  if state=="dead" then
   soldier.clock-=1
   if soldier.clock<=0 then spawn_soldier(soldier) end
  elseif not state then
   soldier.vy-=swarm.gravity
   soldier.vx*=swarm.air_drag
   soldier.vz*=swarm.air_drag
   soldier.x+=soldier.vx
   soldier.y+=soldier.vy
   soldier.z+=soldier.vz
   soldier.spin+=soldier.spin_speed
   for other in all(soldiers) do
    if other.state and other.state!="dead" and dist(soldier.x,soldier.z,other.x,other.z)<swarm.bump then
     throw_soldier(other,soldier.vx*0.7,soldier.vz*0.7)
    end
   end
   if soldier.y<=0 then
    soldier.y=0
    fell_soldier(soldier)
   end
  else
   local heat=heat_at[flr(soldier.x)+flr(soldier.z)*32]
   if heat then
    soldier.chill=max(soldier.chill,breath.chill)
    if state!="burning" then soldier.hp-=heat end
    if breath.ignites>0 and state!="burning" then
     soldier.state,soldier.clock="burning",swarm.burn_frames
     sfx(scream_sound)
    end
   end
   soldier.chill=max(soldier.chill-1,0)
   local speed=swarm.speed*(soldier.chill>0 and 0.5 or 1)
   local to_x,to_z
   if state=="burning" then
    soldier.clock-=1
    if soldier.clock%4==0 then add_puff(breaths.flame,soldier.x,1,soldier.z,0,0.05,0) end
    local angle=soldier.slot+soldier.clock/40
    to_x,to_z=soldier.x+cos(angle),soldier.z+sin(angle)
    speed*=2
    if soldier.clock<=0 then soldier.hp=0 end
   else
    local angle=soldier.slot+dragon.age/900
    local ring=swarm.ring*(0.8+soldier.slot*7%1*0.5)
    to_x,to_z=dragon.x+cos(angle)*ring,dragon.z+sin(angle)*ring
   end
   if soldier.hp<=0 then fell_soldier(soldier,state=="burning" or breath.ignites>0) end
   local dx,dz=to_x-soldier.x,to_z-soldier.z
   local length=max(sqrt(dx*dx+dz*dz),0.01)
   local step=min(speed,length)
   soldier.x=mid(0.3,soldier.x+dx/length*step,plane_size-0.3)
   soldier.z=mid(0.3,soldier.z+dz/length*step,plane_size-0.3)
   soldier.walk+=step
   soldier.heading=atan2(dragon.x-soldier.x,dragon.z-soldier.z)
   for part in all(body) do
    local px,pz,radius=unpack(part)
    local distance=dist(soldier.x,soldier.z,px,pz)
    if distance<radius+swarm.reach and soldier.state!="dead" then
     local away_x,away_z=(soldier.x-px)/max(distance,0.01),(soldier.z-pz)/max(distance,0.01)
     if charging then
      throw_soldier(soldier,
       cos(dragon.heading)*dragon.speed*swarm.throw+away_x*swarm.scatter,
       sin(dragon.heading)*dragon.speed*swarm.throw+away_z*swarm.scatter)
      dragon.speed*=1-swarm.drag
      impact(swarm.impact)
     elseif soldier.state then
      soldier.x,soldier.z=px+away_x*(radius+swarm.reach),pz+away_z*(radius+swarm.reach)
      soldier.clock+=1
      if soldier.clock%swarm.strike_every==0 and state=="march" then
       soldier.swing=6
       hurt_dragon(dragon,swarm.damage)
      end
     end
    end
   end
   soldier.swing=max(soldier.swing-1,0)
  end
 end
end

function add_soldiers()
 for soldier in all(soldiers) do
  add_item(soldier.x,chest_y,soldier.z,function() draw_soldier(soldier) end,true)
 end
end

function draw_soldier(soldier)
 local x,y=project(soldier.x,0,soldier.z)
 local state,tabard=soldier.state,colours.foe
 if state!="dead" then
  fillp(0x5a5a.8)
  ovalfill(x-2,y-1,x+2,y+1,4)
  fillp()
 end
 if state=="burning" then tabard=8+soldier.clock%3 end
 if state=="dead" then
  local colour=soldier.burnt and 0 or tabard
  line(x-3,y,x+2,y-1,soldier.burnt and 5 or 13)
  circfill(x-1,y-1,1,colour)
  return
 end
 local _,top=project(soldier.x,soldier.y,soldier.z)
 if not state then
  local spin=soldier.spin
  local head_x,head_y=x+cos(spin)*8,top-sin(spin)*8
  line(x,top,head_x,head_y,13)
  circfill((x+head_x)/2,(top+head_y)/2,2,tabard)
  circfill(head_x,head_y,1,6)
  return
 end
 local forward_x,forward_z=cos(soldier.heading),sin(soldier.heading)
 local stride=sin(soldier.walk/0.9)*2
 line(x-1,y,x-1+stride,y-6,13)
 line(x+1,y,x+1-stride,y-6,13)
 circfill(x,y-9,2,0)
 circfill(x,y-9,1,tabard)
 circfill(x,y-13,1,6)
 local reach=soldier.swing>0 and 6 or 3
 line(x,y-10,x+forward_x*reach,y-10+forward_z*reach*depth_squash-4,7)
end
