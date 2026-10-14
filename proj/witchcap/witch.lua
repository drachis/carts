-- witch.lua : the player. x is her middle and y her feet, in pixels.
--
-- the ground is solid all the way down, so a single point at her feet is
-- enough to stop her at a step; branches never block, they only catch her
-- when she comes down onto them from above.

function reset_witch()
 witch={
  x=cauldron_x,y=ground_top(cauldron_x),vx=0,vy=0,facing=1,
  grounded=true,air_frames=0,jump_buffer=0,poison=0,
  flying=0,broom_wait=0,
  -- poison counts down from poison_full; dose is how many wrong
  -- mushrooms deep she is
  dose=1,poison_full=poison_frames,trip=0,unsteady=0,
 }
end

function update_witch()
 local w=witch
 w.poison=max(w.poison-1)
 -- the poison is in her for eleven seconds, and another wrong mushroom
 -- in that time is a bigger dose; but what it does to her trails off
 -- and is gone in the last quarter of it. trip is how strongly she
 -- feels it, from 1 down to 0.
 w.trip=max(w.poison/w.poison_full*4-1)/3
 -- it slows her, a little at one dose and to a third at eight
 local top_speed=run_speed/(1+w.trip*min(w.dose,9)/4)
 -- and at nine doses she has had too much: she sits down where she is,
 -- and can not walk, jump, fly or pick for five seconds
 w.sat=w.dose>=9 and w.poison>w.poison_full-sit_frames
 -- from six doses, for as long as she feels it, she cannot tell one
 -- mushroom from another (draw_mushrooms, pick_mushroom); but once she
 -- has sat out nine, her head has cleared enough to tell them again
 w.confused=w.trip>0 and w.dose>5 and (w.dose<9 or w.sat)
 -- and how unsteady the world about her is (unsettled, in forest.lua):
 -- a little from three doses, wholly when she is confused
 w.unsteady=w.confused and 1 or w.trip>0 and w.dose>2 and 0.4 or 0

 -- down: a cackle, for the joy of it
 if btnp(3) then
  say("hee hee hee!",11,true)
  sfx(13)
 end

 -- up: the broom. it carries her a screen's width the way she faces,
 -- skimming the ground, and then has to rest.
 w.broom_wait=max(w.broom_wait-1)
 if btnp(2) and w.broom_wait==0 and not w.sat then
  w.flying,w.broom_wait=broom_frames,broom_rest
  -- it flies level, at the height she was at when she called it
  w.fly_y=w.y
  sfx(7)
 end
 if w.flying>0 then
  w.flying-=1
  -- poisoned, she flies drunk: the broom goes no faster than she walks
  -- unpoisoned, and wobbles up and down over the ground, more with the
  -- dose, before it sets her down. it keeps the way she was facing and
  -- still clears what is ahead.
  local pace,weave=broom_speed,0
  if w.trip>0 then
   pace=run_speed
   -- two smooth swells in a flight, with no corner at the bottom
   weave=(1-cos(w.flying/20))*(3+min(w.dose,9)*1.5)
  end
  w.x+=w.facing*pace
  -- it lifts only for ground that is in its way, just enough to skim
  -- it, and does not come down again until the flight is over. it
  -- looks two tiles and more ahead, and she is eased towards the height
  -- it wants, so that she swoops over a step and does not jump.
  w.fly_y=min(w.fly_y,min(ground_top(w.x),ground_top(w.x+w.facing*28))-broom_height)
  w.y+=(w.fly_y-weave-w.y)/4
  w.vx,w.vy,w.grounded,w.air_frames=w.facing*run_speed,0,false,coyote_frames
  if w.flying%2==0 then burst(w.x-w.facing*8,w.y-3,1,10,0.4) end
  return
 end

 local direction=0
 if btn(0) then direction=-1 end
 if btn(1) then direction=1 end
 if w.sat then direction=0 end
 if direction==0 then
  -- to a stop: left to itself a leftward speed shrinks to the smallest
  -- number below zero and stays there, and she creeps for ever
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

 -- a jump pressed just before landing, or just after walking off an
 -- edge, still counts
 if btnp(4) and not w.sat then w.jump_buffer=6 end
 if w.jump_buffer>0 and w.air_frames<coyote_frames then
  w.vy=-jump_speed
  w.air_frames=coyote_frames
  w.jump_buffer=0
  sfx(0)
 end
 w.jump_buffer=max(w.jump_buffer-1)
 -- letting go early makes a short hop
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
 -- frame 0 stands, 1..4 walk, 5 rises and 6 falls
 local frame=0
 if not w.grounded then
  frame=w.vy<0 and 5 or 6
 elseif abs(w.vx)>0.2 then
  frame=1+w.x\5%4
 end
 -- on the broom she sits as she falls, and the broom is drawn under
 -- her: a brown stick with a yellow brush at its tail
 if w.flying>0 then
  frame=6
  local tail=w.x-w.facing*10
  line(tail,w.y-1,w.x+w.facing*9,w.y-3,4)
  for bristle=-2,2 do
   line(tail,w.y-1,tail-w.facing*5,w.y-1+bristle,10)
  end
 end
 -- while she feels a third dose or more her face is green, and her hat
 -- and dress and their shadow pulse through the bright colours, out of
 -- step
 if w.trip>0 and w.dose>2 then
  pal(15,11)
  pal(13,8+(t()*8)\1%7)
  pal(2,8+(t()*8+3)\1%7)
 end
 -- sat down, she has a picture of her own
 spr(w.sat and 170 or 32+frame*2,w.x-8,w.y-16,2,2,w.facing<0)
 pal(15,15)
 pal(13,13)
 pal(2,2)
 -- and a ring of little mushrooms goes round her head, one of each
 -- family, each changing from form to form of its family as it goes:
 -- the confusion has gone to her head
 if w.sat then
  for family=0,6 do
   local turn=t()/2+family/7
   spr(64+family*4+(t()*3+family*1.3)\1%4,
    w.x-4+cos(turn)*16,w.y-28+sin(turn)*5)
  end
 end
end
