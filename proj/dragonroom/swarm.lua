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
 parse_record("y=0,vy=0,state=march,chill=0,walk=0,swing=0,step_x=0,step_z=0",",",soldier).hp=swarm.hp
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
 local body=body_of(dragon)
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
   if state=="burning" then
    soldier.clock-=1
    if soldier.clock%4==0 then add_puff(breaths.flame,soldier.x,1,soldier.z,0,0.05,0) end
    if soldier.clock<=0 then fell_soldier(soldier,true) end
   else
    local heat=heat_at[cell_of(soldier.x,0,soldier.z)]
    if heat then
     soldier.hp-=heat
     soldier.chill=max(soldier.chill,breath.chill)
     if breath.ignites>0 then
      soldier.state,soldier.clock="burning",swarm.burn_frames
      sfx(scream_sound)
     end
    end
    if soldier.hp<=0 then fell_soldier(soldier) end
   end
   soldier.chill=max(soldier.chill-1,0)
   if (soldier.slot*swarm.count+dragon.age)%swarm.think<1 then
    local speed,angle,ring=swarm.speed*(soldier.chill>0 and 0.5 or 1),soldier.slot+dragon.age/900,swarm.ring*(0.8+soldier.slot*7%1*0.5)
    local to_x,to_z=dragon.x+cos(angle)*ring,dragon.z+sin(angle)*ring
    if soldier.state=="burning" then
     angle=soldier.slot+soldier.clock/40
     to_x,to_z,speed=soldier.x+cos(angle),soldier.z+sin(angle),speed*2
    end
    local dx,dz=to_x-soldier.x,to_z-soldier.z
    local length=max(sqrt(dx*dx+dz*dz),0.01)
    local step=min(speed,length/swarm.think)/length
    soldier.step_x,soldier.step_z=dx*step,dz*step
    soldier.heading=atan2(dragon.x-soldier.x,dragon.z-soldier.z)
   end
   soldier.x=mid(0.3,soldier.x+soldier.step_x,plane_size-0.3)
   soldier.z=mid(0.3,soldier.z+soldier.step_z,plane_size-0.3)
   soldier.walk+=abs(soldier.step_x)+abs(soldier.step_z)
   if dist(soldier.x,soldier.z,dragon.x,dragon.z)<6 then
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
 local state=soldier.state
 pal(12,state=="burning" and 8+soldier.clock%3 or colours.foe)
 if soldier.burnt then pal{[12]=0,[6]=5,[7]=5,[15]=5,[13]=0,[5]=0,[4]=0} end
 if state=="dead" then
  spr(70,x-8,y-11,2,2)
  return
 end
 fillp(0x5a5a.8)
 ovalfill(x-3,y-1,x+3,y+1,4)
 fillp()
 if not state then
  local _,top=project(soldier.x,soldier.y,soldier.z)
  spr(68+flr(soldier.spin*16)%4*2,x-8,top-15,2,2)
  return
 end
 local frame=state=="burning" and 67 or soldier.swing>0 and 66 or 64+flr(soldier.walk*2)%2
 spr(frame,x-4,y-15,1,2,cos(soldier.heading)<0)
end
