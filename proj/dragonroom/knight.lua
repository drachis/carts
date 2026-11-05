function knight_door()
 if building.hp>0 then
  local x,_,z=from_building(0,0,building.depth/2+0.6)
  return x,z
 end
 return plane_margin+1,plane_size-plane_margin-1
end

function reset_knight()
 local x,z=knight_door()
 foe={x=x,z=z,hp=knight.max_hp,heading=0.75,clock=0,walk=0,chill=0,hurt=0,swing=0,dead=0}
end

function nearest_foot(dragon)
 local best,best_distance
 for leg in all(dragon.legs) do
  local distance=dist(foe.x,foe.z,leg.x,leg.z)
  if not best or distance<best_distance then best,best_distance=leg,distance end
 end
 return best,best_distance
end

function wound_knight(kind)
 if foe.dead>0 or kind.wounds==0 then return end
 foe.hp-=kind.wounds*(foe.guard and knight.guard_block or 1)
 foe.hurt=3
 foe.chill=max(foe.chill,kind.chill)
 if foe.hp<=0 then kill_knight() end
end

function kill_knight()
 foe.dead=knight.respawn
 sfx(knight_sound)
end

function crush_knight(leg)
 if foe.dead==0 and dist(foe.x,foe.z,leg.x,leg.z)<knight.crush then kill_knight() end
end

function update_knight(dragon)
 foe.hurt=max(foe.hurt-1,0)
 foe.chill=max(foe.chill-1,0)
 foe.swing=max(foe.swing-1,0)
 if foe.dead>0 then
  foe.dead-=1
  if foe.dead==0 then reset_knight() end
  return
 end
 local foot,distance=nearest_foot(dragon)
 distance=max(distance,0.01)
 local away_x,away_z=(foe.x-foot.x)/distance,(foe.z-foot.z)/distance
 foe.heading=atan2(dragon.x-foe.x,dragon.z-foe.z)
 foe.clock=(foe.clock+1)%knight.cycle
 local clock,speed=foe.clock,knight.speed*(foe.chill>0 and knight.chill_slow or 1)
 foe.guard=clock>=knight.guard_at and clock<knight.gather_at
 foe.gathering=clock>=knight.gather_at and clock<knight.lunge_at
 local step=0
 if clock==0 then foe.lunged=false end
 if clock<knight.guard_at then
  if distance>knight.reach then
   step=speed
  elseif clock%knight.strike_every==0 then
   foe.swing=8
   hurt_dragon(dragon,knight.damage)
  end
 elseif foe.gathering then
  step=-speed*knight.back_off
 elseif not foe.lunged then
  step=knight.lunge_speed
  if distance<knight.reach then
   foe.swing,foe.lunged=8,true
   hurt_dragon(dragon,knight.damage*3)
  end
 end
 step=min(step,distance-knight.reach*0.8)
 local move_x,move_z=-away_x*step,-away_z*step
 foe.x=mid(0.5,foe.x+move_x,plane_size-0.5)
 foe.z=mid(0.5,foe.z+move_z,plane_size-0.5)
 if inside_building(foe.x,0,foe.z,0.3) then foe.x-=move_x foe.z-=move_z end
 foe.walk+=abs(move_x)+abs(move_z)
end

function hurt_dragon(dragon,amount)
 dragon.hp=max(dragon.hp-amount,0)
 dragon.hurt=4
 sfx(hit_sound)
end

function add_knight()
 add_item(foe.x,chest_y,foe.z,function()
  local x,y=project(foe.x,0,foe.z)
  local forward_x,forward_z=cos(foe.heading),sin(foe.heading)
  local out_x,out_z=-forward_z,forward_x
  fillp(0x5a5a.8)
  ovalfill(x-4,y-2,x+4,y+2,4)
  fillp()
  if foe.hurt>0 or foe.gathering and foe.clock%4<2 then
   for colour=0,15 do pal(colour,7) end
  end
  local tabard=colours.foe
  if foe.dead>0 then
   local head_x,head_y=project(foe.x+out_x*0.8,0.2,foe.z+out_z*0.8)
   line(x,y,head_x,head_y,13)
   circfill(x,y-1,2,tabard)
   circfill(head_x,head_y,1,6)
   return
  end
  local function point(ahead,side,up)
   return project(foe.x+forward_x*ahead+out_x*side,up,foe.z+forward_z*ahead+out_z*side)
  end
  local stride=sin(foe.walk/0.9)*0.3
  for side=-1,1,2 do
   local hip_x,hip_y=point(0,side*0.14,0.9)
   local foot_x,foot_y=point(stride*side,side*0.16,0)
   line(hip_x,hip_y,foot_x,foot_y,13)
   line(hip_x+1,hip_y,foot_x+1,foot_y,13)
  end
  local shield_ahead=foe.guard and 0.4 or 0.15
  local shield_x,shield_y=point(shield_ahead,-0.3,1.15)
  local front=forward_z*shield_ahead-out_z*0.3>0
  local function shield()
   ovalfill(shield_x-2,shield_y-3,shield_x+2,shield_y+3,0)
   ovalfill(shield_x-1,shield_y-2,shield_x+1,shield_y+2,tabard)
   pset(shield_x,shield_y,7)
  end
  if not front then shield() end
  local body_x,body_y=point(0,0,1.2)
  circfill(body_x,body_y,3,0)
  circfill(body_x,body_y,2,tabard)
  local head_x,head_y=point(0,0,1.65)
  circfill(head_x,head_y,2,0)
  circfill(head_x,head_y,1,6)
  local visor_x,visor_y=point(0.15,0,1.65)
  pset(visor_x,visor_y,0)
  local plume_x,plume_y=point(-0.2,0,2.1)
  line(head_x,head_y-1,plume_x,plume_y,tabard)
  local hand_x,hand_y=point(0.1,0.3,1.1)
  local swing=foe.swing/8
  local tip_x,tip_y=point(0.3+0.6*swing,0.35,1.1+0.9*(1-swing))
  line(hand_x,hand_y,tip_x,tip_y,7)
  if front then shield() end
  pal()
 end,true)
end
