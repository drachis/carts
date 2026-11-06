function new_dragon(x,z,heading)
 local dragon=parse_record("speed=0,wings=0,flap=0,wings_held=0,jaw=0,bob=0,age=0,charge=0,lunge=0,crouch=0,hurt=0,hop=0,vy=0,throttle=0,pitch=0,cycle=0,rise=0,aim=0,heat=0,overheat=0",",",
  {x=x,z=z,heading=heading,look=heading,hp=dragon_hp,spine={},legs={}})
 local back_x,back_z=-cos(heading),-sin(heading)
 for number=1,tail_nodes+1 do
  local gap=hips_gap+(number-1)*tail_gap
  add(dragon.spine,{x=x+back_x*gap,z=z+back_z*gap})
 end
 for number=1,4 do
  local leg={side=number%2*2-1,front=number<3,
   group=(number==1 or number==4) and 1 or 2,lift=0,step=0}
  dragon.legs[number]=leg
  leg.x,leg.z=rest_of(dragon,leg)
 end
 return dragon
end

function frame_of(dragon,leg)
 if leg.front then return dragon.x,dragon.z,dragon.heading,chest_y+dragon.pitch end
 local hips=dragon.spine[1]
 return hips.x,hips.z,atan2(dragon.x-hips.x,dragon.z-hips.z),hips_y-dragon.pitch
end

function anchor_of(dragon,leg)
 local x,z,heading,y=frame_of(dragon,leg)
 return x-sin(heading)*leg.side*leg_spread,y-leg_drop+dragon.bob,
  z+cos(heading)*leg.side*leg_spread,heading
end

function rest_of(dragon,leg)
 local x,_,z,heading=anchor_of(dragon,leg)
 return x-sin(heading)*leg.side*foot_spread,z+cos(heading)*leg.side*foot_spread
end

function update_dragon(dragon,input)
 local move_x,move_z=(input>>1&1)-(input&1),(input>>3&1)-(input>>2&1)
 dragon.age+=1
 dragon.hurt=max(dragon.hurt-1,0)
 if dragon.overheat>0 then
  dragon.overheat-=1
  input&=15
  add_puff(breaths.smoke,dragon.x,chest_y+1,dragon.z,0,0.1,0)
 end
 dragon.breathing=input&16>0
 if input&32>0 then
  dragon.charge+=1
 elseif dragon.charge>0 then
  if dragon.charge<dash_hold and dragon.hop<=0 then dragon.lunge=pounce_windup end
  dragon.charge=0
 end
 if dragon.lunge>0 then
  dragon.lunge-=1
  if dragon.lunge==0 then
   dragon.vy,dragon.speed=pounce_lift,pounce_speed
   sfx(lunge_sound)
  end
 end
 local flying=dragon.hop>0 or dragon.vy>0
 if flying then
  dragon.hop+=dragon.vy
  dragon.vy-=pounce_gravity
  if dragon.hop<=0 then
   dragon.hop,dragon.vy=0,0
   slam(dragon)
  end
 end
 dragon.dashing=dragon.charge>=dash_hold
 if dragon.breathing then
  dragon.aim=mid(-twist_max,dragon.aim-move_x*twist_rate,twist_max)
 else
  dragon.heading-=move_x*(flying and 0 or dragon.dashing and dash_turn or turn_rate)
  dragon.aim*=twist_return
 end
 dragon.look=dragon.heading+dragon.aim
 dragon.throttle=mid(-throttle_reverse,dragon.throttle-move_z*throttle_rate,1)
 local top=dragon.overheat>0 and 0 or dragon.throttle*run_max*(dragon.breathing and breath_walk or 1)
 if dragon.dashing then
  top=dash_max
  dragon.wings_held=2
 end
 if flying then top=dragon.speed end
 if dragon.speed>top then
  dragon.speed+=(top-dragon.speed)*dash_brake
 else
  dragon.speed+=min(top-dragon.speed,dragon.dashing and dash_accel or walk_accel)
 end
 dragon.crouch+=(((dragon.dashing or dragon.lunge>0) and 1 or 0)-dragon.crouch)/4
 local edge=plane_size-plane_margin
 dragon.x=mid(plane_margin,dragon.x+cos(dragon.heading)*dragon.speed,edge)
 dragon.z=mid(plane_margin,dragon.z+sin(dragon.heading)*dragon.speed,edge)
 follow_spine(dragon)
 step_legs(dragon)
 dragon.heat=max(0,dragon.heat+(dragon.breathing and breath.heat or 0)+(dragon.dashing and dash_heat or 0)-cool_rate-dragon.wings*wing_vent)
 if dragon.heat>=1 then
  dragon.heat,dragon.overheat=overheat_rest,overheat_frames
  sfx(hiss_sound)
 end
 if dragon.heat>vent_at then dragon.wings_held=2 end
 dragon.wings_held=max(dragon.wings_held-1,0)
 local spread=dragon.wings_held>0 and (dragon.dashing and dash_wings or 1) or 0
 dragon.wings+=mid(-wing_speed,spread-dragon.wings,wing_speed)
 local flap=dragon.flap+flap_speed*dragon.wings
 if flap>=1 then sfx(flap_sound) end
 dragon.flap=flap%1
 dragon.jaw+=(((dragon.breathing or dragon.vy<0) and 1 or 0)-dragon.jaw)/2.5
end

function follow_spine(dragon)
 local leader_x,leader_z=dragon.x,dragon.z
 local back_x,back_z=-cos(dragon.heading),-sin(dragon.heading)
 for number,node in ipairs(dragon.spine) do
  local gap,pull=tail_gap,tail_stiffness*tail_loosen^(number-2)
  if number==1 then gap,pull=hips_gap,hips_follow end
  node.x+=(leader_x+back_x*gap-node.x)*pull
  node.z+=(leader_z+back_z*gap-node.z)*pull
  local dx,dz=node.x-leader_x,node.z-leader_z
  local length=sqrt(dx*dx+dz*dz)
  if length>0 then
   back_x,back_z=dx/length,dz/length
   node.x,node.z=leader_x+back_x*gap,leader_z+back_z*gap
  end
  leader_x,leader_z=node.x,node.z
 end
end

function step_legs(dragon)
 if dragon.hop>0 then
  for leg in all(dragon.legs) do
   local x,z=rest_of(dragon,leg)
   local rising=dragon.vy>0
   local reach=leg.front and pounce_reach or -pounce_reach*(rising and 0.8 or 0.3)
   leg.x,leg.z,leg.step=x+cos(dragon.heading)*reach,z+sin(dragon.heading)*reach,0
   leg.lift=leg.front and dragon.hop+0.4 or max(0,dragon.hop-(rising and 0.6 or 0.1))
  end
  dragon.bob,dragon.pitch=dragon.hop-dragon.crouch*crouch_drop,0
  return
 end
 local gallop=dragon.throttle>=gallop_at and dragon.speed>run_max*gallop_hold
 dragon.rise+=((gallop and gallop_rise or 0)-dragon.rise)/8
 if gallop then
  dragon.cycle=(dragon.cycle+dragon.speed/gallop_length)%1
  local lift,pitch=0,0
  for number,leg in ipairs(dragon.legs) do
   local phase=(dragon.cycle+gallop_offsets[number])%1
   local rest_x,rest_z=rest_of(dragon,leg)
   local ahead=gallop_length*(leg.front and gallop_reach or gallop_push)
   local _,_,_,length=knee_of(dragon,leg)
   if phase<gallop_duty and length<2*leg_bone then
    if leg.step>0 then
     leg.step,leg.lift=0,0
     crush_swarm(leg)
     add_puff(breaths.dust,leg.x,0.2,leg.z,0,0.03,0)
     if leg.side>0 then sfx(step_sound) end
    end
   else
    if leg.step==0 then leg.from_x,leg.from_z=leg.x,leg.z end
    local through=phase<gallop_duty and 1 or (phase-gallop_duty)/(1-gallop_duty)
    local reach=1-(1-through)^2
    leg.step,leg.frames=1,4
    leg.x=leg.from_x+(rest_x+cos(dragon.heading)*ahead-leg.from_x)*reach
    leg.z=leg.from_z+(rest_z+sin(dragon.heading)*ahead-leg.from_z)*reach
    leg.lift=-sin(through/2)*gallop_lift*(leg.front and gallop_arm or 1)
   end
   lift+=leg.lift
   pitch+=leg.front and leg.lift or -leg.lift
  end
  dragon.bob,dragon.pitch=lift*0.05+dragon.rise-dragon.crouch*crouch_drop,pitch*gallop_rock
  return
 end
 dragon.pitch=0
 local lifted,moving={0,0},dragon.speed>0.01
 local frames=max(3,flr(step_frames*walk_max/max(dragon.speed,walk_max)+0.5))
 for leg in all(dragon.legs) do
  if leg.step>0 then lifted[leg.group]+=1 end
 end
 for group=1,2 do
  if lifted[group]==0 and lifted[3-group]==0 then
   local due
   for leg in all(dragon.legs) do
    if leg.group==group then
     local rest_x,rest_z=rest_of(dragon,leg)
     local off=dist(leg.x,leg.z,rest_x,rest_z)
     if off>step_dist or off>settle_dist and not moving then due=true end
    end
   end
   if due then
    for leg in all(dragon.legs) do
     if leg.group==group then
      leg.step,leg.frames,leg.from_x,leg.from_z=frames,frames,leg.x,leg.z
     end
    end
    lifted[group]=2
   end
  end
 end
 local lift=0
 for leg in all(dragon.legs) do
  if leg.step>0 then
   local rest_x,rest_z=rest_of(dragon,leg)
   local lead=dragon.speed*leg.frames*step_lead
   local to_x=rest_x+cos(dragon.heading)*lead
   local to_z=rest_z+sin(dragon.heading)*lead
   leg.step-=1
   if leg.step==0 then
    if leg.side>0 then sfx(step_sound) end
    crush_swarm(leg)
   end
   local through=1-leg.step/leg.frames
   leg.x=leg.from_x+(to_x-leg.from_x)*through
   leg.z=leg.from_z+(to_z-leg.from_z)*through
   leg.lift=-sin(through/2)*step_lift*min(1,dist(leg.from_x,leg.from_z,to_x,to_z)/step_dist+0.3)
  else
   leg.lift=0
  end
  lift+=leg.lift
 end
 dragon.bob=lift*0.08+dragon.rise+sin(dragon.age/90)*0.03-dragon.crouch*crouch_drop
end

function dist(x0,z0,x1,z1)
 local dx,dz=(x1-x0)/4,(z1-z0)/4
 return sqrt(dx*dx+dz*dz)*4
end

function knee_of(dragon,leg)
 local x,y,z,heading=anchor_of(dragon,leg)
 local dx,dy,dz=leg.x-x,leg.lift-y,leg.z-z
 local length=sqrt(dx*dx+dy*dy+dz*dz)
 local reach=min(length/2,leg_bone)
 local out=sqrt(leg_bone*leg_bone-reach*reach)
 local bend=leg.front and -1 or 1
 local bend_x=cos(heading)*bend-sin(heading)*leg.side*0.4
 local bend_z=sin(heading)*bend+cos(heading)*leg.side*0.4
 local along=(bend_x*dx+bend_z*dz)/length
 local px,py,pz=bend_x-dx/length*along,-dy/length*along,bend_z-dz/length*along
 local size=sqrt(px*px+py*py+pz*pz)
 return x+dx/2+px/size*out,y+dy/2+py/size*out,z+dz/2+pz/size*out,length
end

function head_of(dragon)
 local forward=head_forward+dragon.jaw*0.3+dragon.crouch*0.5+dragon.hop*0.6
 return dragon.x+cos(dragon.look)*forward,
  head_y+dragon.bob*1.5+dragon.pitch*1.5-dragon.jaw*head_drop,
  dragon.z+sin(dragon.look)*forward
end

function body_of(dragon)
 local hips=dragon.spine[1]
 local head_x,_,head_z=head_of(dragon)
 return {{dragon.x,dragon.z,chest_r},{head_x,head_z,head_r+0.3},{hips.x,hips.z,hips_r}}
end

function mouth_of(dragon)
 local x,y,z=head_of(dragon)
 return x+cos(dragon.look)*0.8,y-0.2,z+sin(dragon.look)*0.8
end
