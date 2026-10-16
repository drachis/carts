function new_hero(x,y)
 return {x=x,y=y,vx=0,vy=0,facing=1,coyote=0,buffer=0,dashes=dash_max,dash_timer=0,wall_run=wall_run_length,roof_run=roof_run_length,held=0,charge=0,state="ground"}
end

function slide(hero,dx,dy,climb)
 local amount=dx+dy
 while amount!=0 do
  local part=mid(-1,amount,1)
  amount-=part
  local x,y=hero.x+(dx!=0 and part or 0),hero.y+(dy!=0 and part or 0)
  if climb and box_hits(x,y,hero_w,hero_h) and not box_hits(x,y-1,hero_w,hero_h) then y-=1 end
  if box_hits(x,y,hero_w,hero_h) then
   if dx!=0 then hero.x=flr(hero.x) else hero.y=flr(hero.y) end
   return true
  end
  hero.x,hero.y=x,y
 end
end

function toward(value,target,step)
 return value<target and min(value+step,target) or max(value-step,target)
end

function update_hero(hero,input)
 local pressed=input&~hero.held
 hero.held=input
 local x_intent=(input&2>0 and 1 or 0)-(input&1>0 and 1 or 0)
 local jump_held=input&16>0
 local ground=box_hits(hero.x,hero.y+1,hero_w,hero_h)
 local wall=box_hits(hero.x-1,hero.y,hero_w,hero_h-2) and -1 or box_hits(hero.x+1,hero.y,hero_w,hero_h-2) and 1 or 0
 local on_roof=not ground and input&4>0 and hero.roof_run>0 and box_hits(hero.x,hero.y-1,hero_w,hero_h)
 if x_intent!=0 then hero.facing=x_intent end
 if ground then
  if hero.state=="air" then sfx(snd_land) end
  hero.coyote,hero.dashes,hero.wall_run,hero.roof_run,hero.y=coyote_frames,dash_max,wall_run_length,roof_run_length,flr(hero.y)
 else
  hero.coyote=max(hero.coyote-1,0)
 end
 local dash=pressed&16>0 and hero.dash_timer==0 and (ground and input&8>0 or not ground and hero.coyote==0 and wall==0 and hero.dashes>0)
 hero.buffer=pressed&16>0 and not dash and jump_buffer or max(hero.buffer-1,0)
 if dash then
  if not ground then hero.dashes-=1 end
  sfx(snd_dash)
  hero.dash_timer,hero.vx,hero.vy=dash_frames,(x_intent!=0 and x_intent or hero.facing)*dash_speed,0
 end
 local into_wall=wall!=0 and x_intent==wall and not ground
 if hero.dash_timer>0 then
  hero.dash_timer-=1
  hero.state="dash"
 else
  if ground or on_roof then
   if x_intent==0 then
    hero.vx=toward(hero.vx,0,idle_fric)
   elseif hero.vx*x_intent<0 then
    hero.vx+=x_intent*skid_fric
   else
    hero.vx=x_intent*min(max(abs(hero.vx),run_start)+run_accel,max(abs(hero.vx)-idle_fric,run_max))
   end
  elseif x_intent!=0 and hero.vx*x_intent<run_max then
   hero.vx=mid(-run_max,hero.vx+x_intent*air_accel,run_max)
  end
  if on_roof then
   hero.roof_run-=1
   hero.vy=0
   hero.state="roof_run"
  elseif into_wall and hero.vy<0 and hero.wall_run>0 then
   hero.wall_run-=1
   hero.vy=-wall_run_speed
   hero.state="wall_run"
  else
   local heavy=input&8>0 and not into_wall
   hero.vy=ground and hero.vy>=0 and 0 or min(hero.vy+(heavy and heavy_fall_accel or jump_held and hero.vy<0 and hover_accel or fall_accel),into_wall and wall_slide_speed or heavy and heavy_fall_max or fall_max)
   hero.state=ground and (x_intent==0 and "ground" or "run") or into_wall and hero.vy>0 and "wall_slide" or "air"
  end
  if hero.buffer>0 then
   if hero.coyote>0 then
    hero.vy,hero.coyote,hero.buffer=-jump_a,0,0
    sfx(snd_jump)
   elseif wall!=0 and not ground then
    hero.vy,hero.vx,hero.buffer,hero.facing=-jump_a,-wall*wall_jump_x,0,-wall
    sfx(snd_wall_jump)
   end
  end
 end
 if slide(hero,hero.vx,0,ground) then hero.vx=0 end
 if ground and hero.vy>=0 and box_hits(hero.x,hero.y+3,hero_w,hero_h) then hero.vy=3 end
 if slide(hero,0,hero.vy) then hero.vy=0 end
end
