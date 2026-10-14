function reset_witch()
 witch={
  x=cauldron_x,y=ground_top(cauldron_x),vx=0,vy=0,facing=1,
  grounded=true,air_frames=0,jump_buffer=0,poison=0,
  flying=0,broom_wait=0,
  dose=1,poison_full=poison_frames,trip=0,unsteady=0,
 }
end

function update_witch()
 local w=witch
 w.poison=max(w.poison-1)
 w.trip=max(w.poison/w.poison_full*4-1)/3
 local top_speed=run_speed/(1+w.trip*min(w.dose,9)/4)
 w.sat=w.dose>=9 and w.poison>w.poison_full-sit_frames
 w.confused=w.trip>0 and w.dose>5 and (w.dose<9 or w.sat)
 local idle=w.sat or mode!="play"
 w.unsteady=w.confused and 1 or w.trip>0 and w.dose>2 and 0.4 or 0

 if btnp(3) and not idle then
  say("hee hee hee!",11,true)
  sfx(13)
 end

 w.broom_wait=max(w.broom_wait-1)
 if btnp(2) and w.broom_wait==0 and not idle then
  w.flying,w.broom_wait=broom_frames,broom_rest
  w.fly_y=w.y
  sfx(7)
 end
 if w.flying>0 then
  w.flying-=1
  local pace,weave=broom_speed,0
  if w.trip>0 then
   pace=run_speed
   weave=(1-cos(w.flying/20))*(3+min(w.dose,9)*1.5)
  end
  w.x+=w.facing*pace
  w.fly_y=min(w.fly_y,min(ground_top(w.x),ground_top(w.x+w.facing*28))-broom_height)
  w.y+=(w.fly_y-weave-w.y)/4
  w.vx,w.vy,w.grounded,w.air_frames=w.facing*run_speed,0,false,coyote_frames
  if w.flying%2==0 then burst(w.x-w.facing*8,w.y-3,1,10,0.4) end
  return
 end

 local direction=0
 if btn(0) then direction=-1 end
 if btn(1) then direction=1 end
 if idle then direction=0 end
 if direction==0 then
  w.vx*=0.8
  if abs(w.vx)<0.05 then w.vx=0 end
 else
  w.facing=direction
  w.vx=mid(-top_speed,w.vx+direction*run_accel,top_speed)
 end
 local new_x=w.x+w.vx
 if ground_at(new_x+sgn(w.vx)*3,w.y-1) then
  w.vx=0
 else
  w.x=new_x
 end

 if btnp(4) and not idle then w.jump_buffer=6 end
 if w.jump_buffer>0 and w.air_frames<coyote_frames then
  w.vy=-jump_speed
  w.air_frames=coyote_frames
  w.jump_buffer=0
  sfx(0)
 end
 w.jump_buffer=max(w.jump_buffer-1)
 if not btn(4) and w.vy<-1 then w.vy=-1 end

 w.vy=min(w.vy+gravity,4)
 local old_y=w.y
 w.y+=w.vy
 w.grounded=false
 if w.vy>=0 then
  for side=-2,2,4 do
   local tile=tile_at(w.x+side,w.y)
   local tile_top=w.y\8*8
   if fget(tile,0) or fget(tile,1) and old_y<=tile_top then
    w.y,w.vy,w.grounded=tile_top,0,true
   end
  end
 end
 w.air_frames=w.grounded and 0 or min(w.air_frames+1,coyote_frames)
end

function draw_witch()
 local w=witch
 local frame=0
 if not w.grounded then
  frame=w.vy<0 and 5 or 6
 elseif abs(w.vx)>0.2 then
  frame=1+w.x\5%4
 end
 if w.flying>0 then
  frame=6
  local tail=w.x-w.facing*10
  line(tail,w.y-1,w.x+w.facing*9,w.y-3,4)
  for bristle=-2,2 do
   line(tail,w.y-1,tail-w.facing*5,w.y-1+bristle,10)
  end
 end
 if w.trip>0 and w.dose>2 then
  pal(15,11)
  pal(13,8+(t()*8)\1%7)
  pal(2,8+(t()*8+3)\1%7)
 end
 spr(w.sat and 170 or 32+frame*2,w.x-8,w.y-16,2,2,w.facing<0)
 pal()
 if w.sat then
  for family=0,6 do
   local turn=t()/2+family/7
   spr(64+family*4+(t()*3+family*1.3)\1%4,
    w.x-4+cos(turn)*16,w.y-28+sin(turn)*5)
  end
 end
end
