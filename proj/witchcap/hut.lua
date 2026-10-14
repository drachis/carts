function reset_hut()
 hut={x=cauldron_x-100,facing=1,turn=1,feet={},settle=0,her_pace=0,still=0}
 hut.body_x=hut.x
 hut.sway,hut.sway_speed=0,0
 hut.rise=0
 hut.walk,hut.going=0
 hut.smoke,hut.chimney_x,hut.chimney_y={},hut.x,0
 for number=1,2 do
  local side=number*2-3
  add(hut.feet,{
   x=hut.x+side*hut_hips*4,hip=side*hut_hips,step=0,frames=hut_step_frames,
  })
 end
end

function update_hut()
 local away=witch.x-hut_offset-hut.x
 if abs(away)>hut_lazy then
  hut.going=true
 elseif abs(away)<3 then
  hut.going=false
 end
 hut.her_pace+=(abs(witch.x-(hut.seen_x or witch.x))-hut.her_pace)/10
 hut.still=witch.x==hut.seen_x and hut.still+1 or 0
 hut.seen_x=witch.x
 local fastest=min(hut_run,max(hut_speed,hut.her_pace*1.3+0.4))
 local want=hut.going and mid(-fastest,away/hut_keenness,fastest) or 0
 hut.walk+=(want-hut.walk)/(abs(want)<abs(hut.walk) and 8 or max(16-abs(away)/4,3))
 hut.settle=max(hut.settle-1)
 hut.since=(hut.since or 0)+1
 local walk=hut.walk*(1-hut.settle/16)*(1-abs(hut.facing-hut.turn)*0.4)
 hut.x+=walk
 if abs(hut.walk)>0.7 then hut.facing=sgn(hut.walk) end
 hut.turn+=mid(-0.022,hut.facing-hut.turn,0.022)
 hut.sway_speed=(hut.sway_speed+(-walk*lantern_trail-hut.sway)*0.04)*0.94
 hut.sway+=hut.sway_speed
 local running=mid(0,(abs(hut.walk)-hut_speed)/(hut_run-hut_speed),1)
 local step_frames,way=flr(hut_step_frames-running*(hut_step_frames-14)),sgn(hut.walk)
 for number,foot in ipairs(hut.feet) do
  local other=hut.feet[3-number]
  local standing_x,mirror=hut.x+foot.hip*4,2*hut.x-other.x
  if abs(mirror-hut.x)<40 and abs(mirror-other.x)>16 then standing_x=mirror end
  local behind=(hut.x-foot.x)*way
  if foot.step>0 then
   foot.to_x+=walk
   local steps_left=1+running*2
   foot.x+=(foot.to_x-foot.x)*min(steps_left/foot.step,1)
   foot.step=max(foot.step-steps_left)
   if foot.step==0 then
    hut.sway_speed+=hut.facing*0.5
    hut.settle=6*(1-running)
    hut.last_foot,hut.since=number,0
   end
  elseif other.step>0 or hut.settle>0 then
  elseif abs(hut.walk)>0.2 and number!=hut.last_foot and behind>=-8 then
   foot.step,foot.frames=step_frames,step_frames
   local middle=hut.x+walk*step_frames/2
   local to_x=middle+way*mid(12,(middle-other.x)*way,24+24*running)
   if not hut.going then to_x=standing_x end
   if abs(to_x-other.x)<12 then to_x=other.x+way*12 end
   foot.to_x=to_x
  else
   local off_it=clear_of_mushrooms(foot.x,standing_x)
   if hut.still>120 and off_it!=foot.x then standing_x=off_it end
   if not hut.going and abs(hut.walk)<0.2 and abs(foot.x-standing_x)>12
    and (number!=hut.last_foot or hut.since>40) then
    foot.step,foot.frames=24,24
    foot.to_x=standing_x
   end
  end
 end
 local first,second=hut.feet[1],hut.feet[2]
 hut.body_x+=(hut.x-hut.body_x)/4
 local ground=(ground_top(first.x)+ground_top(second.x))/2
 hut.rise+=(min(ground-clearing_row*8,0)-hut.rise)/16
 hut.puff_wait=(hut.puff_wait or 0)-1
 if hut.puff_wait<=0 then
  add(hut.smoke,{x=hut.chimney_x,y=hut.chimney_y,age=0})
  hut.puff_wait=20
 end
 for puff in all(hut.smoke) do
  puff.age+=1
  puff.y-=0.05
  puff.x+=0.1+sin(puff.age/120+puff.y/50)*0.08
  if puff.age>smoke_frames then del(hut.smoke,puff) end
 end
end

function draw_limb(x0,y0,x1,y1,from_radius,to_radius,colour,edge)
 for pass=0,1 do
  for share=0,1,0.05 do
   circfill(x0+(x1-x0)*share,y0+(y1-y0)*share,
    from_radius+(to_radius-from_radius)*share-pass,
    pass==0 and edge or colour)
  end
 end
end

function clear_of_mushrooms(x,from)
 if mode!="title" then
  for mushroom in all(mushrooms) do
   local place=near(mushroom.x)
   if abs(place-witch.x)<8 and abs(x-place)<hut_clearance then
    x=place+sgn((from or x)-place)*hut_clearance
   end
  end
 end
 return x
end

function draw_hut(camera_x,ground_y)
 local x,turn=hut.body_x-camera_x,hut.turn
 local flipped,square=turn<0,abs(turn)
 local sink=0
 for foot in all(hut.feet) do
  if foot.step==0 then
   local spread=abs(foot.x-hut.body_x)
   sink=max(sink,mid(0,30-sqrt(max(1936-spread*spread)),8))
  end
 end
 hut.sink=(hut.sink or 0)+(sink-(hut.sink or 0))/4
 local floor_y=hut_floor+hut.rise+square*3+hut.settle/3+hut.sink
 for number,foot in ipairs(hut.feet) do
  local other,foot_x=hut.feet[3-number],foot.x-camera_x
  local ankle_y=(ground_y or ground_top(foot.x)+view_drop)-16
   +sin(foot.step/foot.frames/2)*8
  local side=foot.x==other.x and number*2-3 or sgn(foot.x-other.x)
  local hip_x,hip_y=x+foot.hip*square+side*15*(1-square),floor_y-4
  local dx,dy=foot_x-hip_x,ankle_y-hip_y
  local distance=sqrt(dx*dx+dy*dy)
  local half=min(distance/2,hut_bone)
  local bend=sqrt(hut_bone*hut_bone-half*half)*turn
  local knee_x,knee_y=hip_x+dx/2-dy/distance*bend,hip_y+dy/2+dx/distance*bend
  draw_limb(knee_x,knee_y,foot_x,ankle_y+2,4,3,14,2)
  draw_limb(hip_x,hip_y,knee_x,knee_y,hut_thigh,6,4,2)
  for feather=-1,1 do
   line(knee_x+feather*4,knee_y,knee_x+feather*6,knee_y+7,4)
  end
  local through=foot.step/foot.frames
  local toes=0
  if through>0 then
   toes=(through>0.25 and through<0.75) and 16 or 8
  end
  sspr(96,64+toes,16,8,foot_x-(flipped and 19 or 13),ankle_y,32,16,flipped)
 end
 local side_width,front_width=42*square,48-20*square
 local left=x-(side_width+front_width)/2
 local side_x,front_x=left,left+side_width
 if flipped then
  side_x,front_x=left+front_width,left
 end
 local top_y,eave_y,reach=floor_y-50,floor_y-28,(side_width+front_width)/2+4
 local back_x=flipped and side_x+side_width or side_x
 for feather=0,2 do
  draw_limb(back_x,eave_y,back_x-turn*(10+feather*5)+sin(t()/2+feather/5)*2,
   top_y-4+feather*9,4,1.5,feather==1 and 2 or 4,2)
 end
 local chimney_x=back_x+turn*8*square
 local function chimney()
  for course=0,3 do
   local over,bottom=-turn*course*course*0.5,eave_y-10-course*5
   rectfill(chimney_x+over-3,bottom-5,chimney_x+over+3,bottom,5)
   line(chimney_x+over-3,bottom,chimney_x+over+3,bottom,2)
   pset(chimney_x+over+course%2*2-1,bottom-3,6)
  end
  rectfill(chimney_x-turn*4.5-4,top_y-10,chimney_x-turn*4.5+4,top_y-8,6)
 end
 if flipped then chimney() end
 hut.chimney_x,hut.chimney_y=chimney_x-turn*4.5+camera_x,top_y-12
 for puff in all(hut.smoke) do
  local age=puff.age/smoke_frames
  circfill(puff.x-camera_x,puff.y,1+age*4,age<0.4 and 7 or age<0.8 and 6 or 13)
 end
 sspr(0,64,33,20,side_x,floor_y-40,side_width,40,flipped)
 sspr(51,64,29,20,front_x,floor_y-40,front_width,40,flipped)
 for y=top_y,eave_y do
  local half=reach*(0.6+0.4*sqrt((y-top_y)/22))
  rectfill(x-half,y,x+half,y,4)
 end
 for strand=-14,14 do
  line(x+strand*reach*0.6/14,top_y,x+strand*reach/14,eave_y+strand*7%4,
   strand*7%5==0 and 15 or strand%2==0 and 2 or 5)
 end
 if not flipped then chimney() end
 local root_x=front_x+front_width/2
 local tip_x,tip_y=root_x+turn*lantern_reach,floor_y-43
 draw_limb(root_x,floor_y-22,root_x+turn*lantern_reach*0.6,floor_y-38,1.5,1.5,4,2)
 draw_limb(root_x,floor_y-31,tip_x,tip_y,3,2,4,2)
 local lamp_x,lamp_y=tip_x+hut.sway,tip_y+lantern_chain-abs(hut.sway)/3
 for link=0,1,0.25 do
  pset(tip_x+(lamp_x-tip_x)*link,tip_y+(lamp_y-tip_y)*link,6)
 end
 fillp(0x5a5a.8)
 circfill(lamp_x,lamp_y+8,8+sin(t()*2),9)
 fillp()
 if t()*10%4<1 then pal(7,10) end
 sspr(112,64,11,19,lamp_x-5,lamp_y,11,19)
 pal(7,7)
 for pane=-1,1,2 do
  if pane*turn<0.3 then
   rectfill(lamp_x+pane*2-1,lamp_y+5,lamp_x+pane*2+1,lamp_y+9,5)
  end
 end
 local beak_x,beak_y=lamp_x+turn*5,lamp_y+11
 line(beak_x,beak_y-1,beak_x+turn*4,beak_y,9)
 line(beak_x,beak_y+1,beak_x+turn*3,beak_y,9)
end
