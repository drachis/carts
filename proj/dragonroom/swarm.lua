function reset_swarm()
 soldiers={}
 for number=1,swarm_count do
  local soldier={slot=number/swarm_count}
  add(soldiers,soldier)
  spawn_soldier(soldier)
 end
end

function spawn_soldier(soldier)
 local doors={}
 for block in all(blocks) do if block.home then add(doors,block) end end
 if #doors==0 then
  soldier.clock=swarm_corpse_frames
  return
 end
 local door,angle=rnd(doors),rnd()
 soldier.x,soldier.z=mid(0.5,door.x+cos(angle)*3,plane_size-0.5),mid(0.5,door.z+sin(angle)*3,plane_size-0.5)
 parse_record("y=0,vy=0,state=march,walk=0,swing=0,step_x=0,step_z=0",",",soldier).hp=swarm_hp
 soldier.clock=flr(rnd(swarm_strike_every))
end

function throw_soldier(soldier,vx,vz)
 soldier.state,soldier.vx,soldier.vz=nil,vx,vz
 soldier.vy=swarm_lift+sqrt(vx*vx+vz*vz)*0.5
 soldier.spin,soldier.spin_speed=0,rnd(0.1)-0.05
 sfx(scream_sound)
end

function fell_soldier(soldier,corpse)
 soldier.state,soldier.clock,soldier.corpse="dead",swarm_corpse_frames,corpse or 70
end

function crush_swarm(leg)
 for soldier in all(soldiers) do
  if soldier.state!="dead" and dist(soldier.x,soldier.z,leg.x,leg.z)<swarm_crush then
   fell_soldier(soldier,crush_corpse)
   impact(1)
  end
 end
end

function room_of(x,z)
 return flr(x/swarm_room)+flr(z/swarm_room)*64
end

function hurt_dragon(dragon,amount)
 dragon.hp=max(dragon.hp-amount,0)
 dragon.hurt=4
 sfx(hit_sound)
end

function slam(dragon)
 impact(slam_impact)
 dragon.heat+=slam_heat
 sfx(collapse_sound)
 dragon.speed*=slam_stop
 for angle=0,1,1/16 do
  add_puff(breaths.dust,dragon.x+cos(angle)*2,0.3,dragon.z+sin(angle)*2,cos(angle)*slam_dust,0.03,sin(angle)*slam_dust)
 end
 shock={x=dragon.x,z=dragon.z,r=chest_r}
 for soldier in all(soldiers) do
  if soldier.state and soldier.state!="dead" and dist(soldier.x,soldier.z,dragon.x,dragon.z)<chest_r then
   fell_soldier(soldier,crush_corpse)
  end
 end
end

function update_shock()
 if not shock then return end
 local x,z,inner=shock.x,shock.z,shock.r
 shock.r+=shock_speed
 local outer=shock.r
 for soldier in all(soldiers) do
  local distance=dist(soldier.x,soldier.z,x,z)
  if soldier.state and soldier.state!="dead" and distance>=inner and distance<outer then
   local push=(1-distance/slam_radius)*slam_throw/distance
   throw_soldier(soldier,(soldier.x-x)*push,(soldier.z-z)*push)
  end
 end
 for block in all(blocks) do
  local distance=dist(block.x,block.z,x,z)
  if block.y<1 and distance>=inner and distance<outer then knock_block(block,0,slam_throw/block.kind.mass,0) end
 end
 if outer>slam_radius then shock=nil end
end

function update_swarm(dragon)
 local body=body_of(dragon)
 local charging=dragon.speed>swarm_knock_speed and dragon.hop<=0
 local taken={}
 for soldier in all(soldiers) do
  if soldier.state and soldier.state!="dead" then taken[room_of(soldier.x,soldier.z)]=soldier end
 end
 for soldier in all(soldiers) do
  local state=soldier.state
  if state=="dead" then
   soldier.clock-=1
   if soldier.clock<=0 then spawn_soldier(soldier) end
  elseif not state then
   fly(soldier,swarm_air_drag,swarm_gravity)
   soldier.spin+=soldier.spin_speed
   for other in all(soldiers) do
    if other.state and other.state!="dead" and dist(soldier.x,soldier.z,other.x,other.z)<swarm_bump then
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
    if soldier.clock<=0 then fell_soldier(soldier,breath.corpse) end
   else
    local heat=heat_at[cell_of(soldier.x,0,soldier.z)]
    if heat then
     soldier.hp-=heat
     soldier.state,soldier.clock="burning",swarm_burn_frames
     sfx(scream_sound)
    end
    if soldier.hp<=0 then fell_soldier(soldier,breath.corpse) end
   end
   if (soldier.slot*swarm_count+dragon.age)%swarm_think<1 then
    local speed,angle,ring=swarm_speed,soldier.slot+dragon.age/900,swarm_ring*(0.8+soldier.slot*7%1*0.5)
    local to_x,to_z=dragon.x+cos(angle)*ring,dragon.z+sin(angle)*ring
    if soldier.state=="burning" then
     angle=soldier.slot+soldier.clock/40
     to_x,to_z,speed=soldier.x+cos(angle),soldier.z+sin(angle),speed*2
    end
    local dx,dz=to_x-soldier.x,to_z-soldier.z
    local length=max(sqrt(dx*dx+dz*dz),0.01)
    local step=min(speed,length/swarm_think)/length
    soldier.step_x,soldier.step_z=dx*step,dz*step
    soldier.heading=atan2(dragon.x-soldier.x,dragon.z-soldier.z)
   end
   local x,z=mid(0.3,soldier.x+soldier.step_x,plane_size-0.3),mid(0.3,soldier.z+soldier.step_z,plane_size-0.3)
   for try in all{{x,z},{x,soldier.z},{soldier.x,z}} do
    local room=room_of(unpack(try))
    if (taken[room] or soldier)==soldier then
     taken[room_of(soldier.x,soldier.z)],taken[room]=nil,soldier
     soldier.x,soldier.z=unpack(try)
     break
    end
   end
   soldier.walk+=abs(soldier.step_x)+abs(soldier.step_z)
   if dist(soldier.x,soldier.z,dragon.x,dragon.z)<6 then
   for part in all(body) do
    local px,pz,radius=unpack(part)
    local distance=dist(soldier.x,soldier.z,px,pz)
    if distance<radius+swarm_reach and soldier.state!="dead" then
     local away_x,away_z=(soldier.x-px)/max(distance,0.01),(soldier.z-pz)/max(distance,0.01)
     if charging then
      throw_soldier(soldier,
       cos(dragon.heading)*dragon.speed*swarm_throw+away_x*swarm_scatter,
       sin(dragon.heading)*dragon.speed*swarm_throw+away_z*swarm_scatter)
      dragon.speed*=1-swarm_drag
      impact(swarm_impact)
     elseif soldier.state then
      soldier.x,soldier.z=px+away_x*(radius+swarm_reach),pz+away_z*(radius+swarm_reach)
      soldier.clock+=1
      if soldier.clock%swarm_strike_every==0 and state=="march" then
       soldier.swing=6
       hurt_dragon(dragon,swarm_damage)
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
 if state=="burning" then pal(12,8+soldier.clock%3) end
 if state=="dead" then
  spr(soldier.corpse,x-8,y-11,2,2)
  return
 end
 fillp(0x5a5a.8)
 ovalfill(x-3,y-1,x+3,y+1,4)
 fillp()
 if not state then
  local _,top=project(soldier.x,soldier.y,soldier.z)
  spr(({68,72,74})[flr(soldier.spin*8)%3+1],x-8,top-15,2,2)
  return
 end
 local flip=cos(soldier.heading)<0
 if soldier.swing>0 and state=="march" then
  spr(76,flip and x-12 or x-4,y-15,2,2,flip)
  return
 end
 spr(state=="burning" and 67 or 64+flr(soldier.walk*2)%2,x-4,y-15,1,2,flip)
end
