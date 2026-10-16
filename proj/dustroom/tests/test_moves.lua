-- test_moves.lua : each movement on its own, from rest on the floor, with
-- its measured numbers printed ("measure ...") so tuning can be compared
-- run to run, and each checked against what the tuning says it should do.

local cases={}
local function case(name,work) add(cases,{name=name,work=work}) end

local function expect(what,ok,detail)
 printh((ok and "pass: " or "error: ")..what.." ("..detail..")")
end

local function run(hero,frames,mask_of)
 for frame=1,frames do update_hero(hero,mask_of(frame)) end
end

case("run",function()
 local hero,frames=new_hero(spawn_x,spawn_y),0
 while hero.vx<run_max and frames<120 do
  update_hero(hero,2)
  frames+=1
 end
 printh("measure run: top speed "..hero.vx.." after "..frames.." frames")
 expect("running reaches run_max and no more",hero.vx==run_max,hero.vx.." in "..frames.." frames")
end)

local function apex(hold_frames)
 local hero=new_hero(spawn_x,spawn_y)
 local top=hero.y
 for frame=1,90 do
  update_hero(hero,frame<=hold_frames and 16 or 0)
  top=min(top,hero.y)
 end
 return spawn_y-top,hero.y
end

case("jump",function()
 local full,landed=apex(90)
 local tap=apex(1)
 printh("measure jump: held "..full.."px, tapped "..tap.."px")
 expect("holding jump goes higher than a tap",full>tap+8,full.." against "..tap)
 expect("a jump lands back on the floor",landed==spawn_y,"lands at "..landed)
end)

case("dash",function()
 local hero=new_hero(spawn_x,spawn_y)
 run(hero,dash_frames,function(frame) return frame==1 and 24 or 0 end)
 local distance=hero.x-spawn_x
 printh("measure dash: "..distance.."px in "..dash_frames.." frames")
 expect("a ground dash covers dash_speed a frame",abs(distance-dash_speed*dash_frames)<1,distance)
 local air=new_hero(spawn_x,spawn_y)
 run(air,6,function(frame) return frame==1 and 16 or 0 end)
 update_hero(air,16)
 expect("O in the air, off walls and past coyote time, dashes",air.state=="dash",air.state)
 run(air,dash_frames+2,function() return 0 end)
 update_hero(air,16)
 expect("an air dash spends the one charge",air.dashes==0 and air.dash_timer==0,"charges "..air.dashes..", timer "..air.dash_timer)
 local ground=new_hero(spawn_x,spawn_y)
 update_hero(ground,16)
 expect("O on the ground still jumps",ground.vy<0 and ground.dash_timer==0,"vy "..ground.vy)
end)

case("wall slide",function()
 local hero=new_hero(8,40)
 local fastest,frames=0,0
 run(hero,60,function()
  if hero.state=="wall_slide" then fastest,frames=max(fastest,hero.vy),frames+1 end
  return 1
 end)
 printh("measure wall slide: "..frames.." frames sliding")
 expect("pressing into a wall slides on it",frames>30,frames.." frames")
 printh("measure wall slide: fastest fall "..fastest.." pressing into the left wall")
 expect("pressing into a wall caps the fall at wall_slide_speed",fastest<=wall_slide_speed,fastest)
end)

case("wall run",function()
 local hero=new_hero(154,70)
 hero.vy=-2
 local start_y,frames=hero.y,0
 run(hero,40,function()
  if hero.state=="wall_run" then frames+=1 end
  return 2
 end)
 local climbed=start_y-hero.y
 printh("measure wall run: "..frames.." frames up the pillar")
 expect("moving up into a wall runs up it for wall_run_length frames",frames==wall_run_length,frames.." frames")
 expect("the wall run climbs",climbed>wall_run_length*wall_run_speed*0.8,climbed.."px")
end)

case("roof run",function()
 local hero=new_hero(84,41)
 local frames,start_x,cling_y=0,hero.x
 run(hero,90,function(frame)
  if hero.state=="roof_run" then
   frames+=1
   cling_y=cling_y or hero.y
  end  return frame<30 and 20 or 6
 end)
 printh("measure roof run: "..frames.." frames on the ceiling at y "..tostr(cling_y)..", from x "..start_x.." to "..hero.x..", ending "..hero.state)
 expect("jumping into the ceiling holding up runs along it for roof_run_length frames",frames==roof_run_length,frames.." frames")
 expect("the roof run clings to the ceiling's underside",cling_y==8,tostr(cling_y))
 expect("then drops away from it",hero.y>8,"y "..hero.y)
end)

case("wall jump",function()
 local hero=new_hero(8,60)
 update_hero(hero,1)
 update_hero(hero,17)
 printh("measure wall jump: vx "..hero.vx..", vy "..hero.vy)
 expect("jumping on a left wall pushes right and up",hero.vx>0 and hero.vy<0 and hero.facing==1,"vx "..hero.vx.." vy "..hero.vy)
end)

case("heavy fall",function()
 local results={}
 for mask in all{0,8} do
  local hero,frames,fastest=new_hero(40,20),0,0
  hero.state="air"
  while hero.state!="ground" and frames<200 do
   update_hero(hero,mask)
   frames+=1
   fastest=max(fastest,hero.vy)
  end
  add(results,{frames,fastest})
 end
 printh("measure heavy fall: from y 20, "..results[1][1].." frames at up to "..results[1][2].." falling, "..results[2][1].." at up to "..results[2][2].." holding down")
 expect("holding down falls faster",results[2][1]<results[1][1] and results[2][2]==heavy_fall_max,results[2][1].." against "..results[1][1].." frames")
end)

case("dust",function()
 start_room()
 local total=filth_left
 printh("measure dust: the room starts with "..total.." dirty faces")
 expect("the room starts dirty",total>40,total)
 expect("the right floor carries leaves",mget(25,30)&17==17,mget(25,30))
 for frame=1,40 do
  update_hero(hero,2)
  clean_around(hero)
 end
 local cleaned,untouched=0,mget(12,30)&1
 for tx=2,6 do cleaned+=1-mget(tx,30)&1 end
 printh("measure dust: "..total-filth_left.." faces cleaned running 40 frames along the left floor, hero at x "..hero.x)
 expect("running cleans the floor under the path",cleaned==5,cleaned.." of 5 tiles")
 expect("running leaves the floor beyond the path",untouched==1,"tile 12: "..untouched)
 reset_filth()
 expect("a reset restores the dust",filth_left==total,filth_left)
end)

local function walk(x,mask,frames)
 local hero,airborne,top=new_hero(x,spawn_y),0,spawn_y
 for frame=1,frames do
  update_hero(hero,mask)
  if hero.state=="air" then airborne+=1 end
  top=min(top,hero.y)
 end
 return hero,airborne,top
end

case("slopes",function()
 local hero,airborne,top=walk(90,2,40)
 printh("measure slopes: over the hill to x "..hero.x..", highest y "..top..", "..airborne.." frames off the ground")
 expect("running over the hill keeps to its surface",airborne==0 and top==spawn_y-8 and hero.y==spawn_y,"top "..top..", ends y "..hero.y)
 hero,airborne=walk(140,2,50)
 printh("measure slopes: up the ramp to x "..hero.x..", y "..hero.y..", "..airborne.." frames off the ground")
 expect("running up the ramp ends on the step",airborne==0 and hero.y==81,"y "..hero.y)
 hero,airborne=new_hero(hero.x,81),0
 for frame=1,40 do
  update_hero(hero,1)
  if hero.state=="air" then airborne+=1 end
 end
 printh("measure slopes: down the ramp to x "..hero.x..", y "..hero.y..", "..airborne.." frames off the ground")
 expect("running down the ramp keeps to it",airborne==0 and hero.y==spawn_y,airborne.." frames off, y "..hero.y)
end)

local function pillar_face(row) return mget(20,row+16)&4 end

case("attacks",function()
 start_room()
 local hero=new_hero(150,50)
 for frame=1,light_frames+2 do update_attack(hero,frame==1 and 32 or 0) end
 printh("measure light attack: pillar face rows 5-9 dirty "..pillar_face(5)..pillar_face(6)..pillar_face(7)..pillar_face(8)..pillar_face(9))
 expect("a light attack cleans the face beside the hero",pillar_face(6)==0 and pillar_face(7)==0,"rows 6,7: "..pillar_face(6)..","..pillar_face(7))
 expect("a light attack does not reach rows above or below",pillar_face(5)==4 and pillar_face(9)==4,"rows 5,9: "..pillar_face(5)..","..pillar_face(9))
 reset_filth()
 hero=new_hero(150,50)
 for frame=1,heavy_hold+heavy_frames+4 do update_attack(hero,frame<=heavy_hold+1 and 32 or 0) end
 printh("measure heavy attack: pillar face rows 5-9 dirty "..pillar_face(5)..pillar_face(6)..pillar_face(7)..pillar_face(8)..pillar_face(9))
 expect("a held X makes a heavy attack that reaches further",pillar_face(5)==0,"row 5: "..pillar_face(5))
end)

case("sounds",function()
 local played,real_sfx={},sfx
 sfx=function(n) played[n]=true end
 start_room()
 run(hero,40,function(frame) return frame==1 and 16 or 0 end)
 run(hero,10,function(frame) return (frame==1 or frame==6) and 16 or 0 end)
 run(hero,30,function() return 0 end)
 hero=new_hero(spawn_x,spawn_y)
 update_attack(hero,32)
 update_attack(hero,0)
 hero=new_hero(8,60)
 update_hero(hero,1)
 update_hero(hero,17)
 local wanted=split"snd_jump,snd_wall_jump,snd_dash,snd_land,snd_light,snd_dust"
 local missing=""
 for name in all(wanted) do if not played[_ENV[name]] then missing..=name.." " end end
 sfx=real_sfx
 expect("each move plays its sound",missing=="","missing: "..missing)
end)

case("menu press",function()
 local real_btn=btn
 btn=function(i) if i then return i==4 end return 16 end
 start_room()
 for frame=1,20 do update_hero(hero,next_input()) end
 btn=real_btn
 expect("O still held from the pause menu does not jump on restart",hero.y==spawn_y,"y "..hero.y)
end)

case("camera",function()
 for spot in all{{8,0},{248,room_w-128}} do
  local hero=new_hero(spot[1],spawn_y)
  local view=new_camera(hero)
  for frame=1,240 do update_camera(view,hero) end
  expect("the camera stays inside the room with the hero at x "..spot[1],abs(view.x-spot[2])<0.5,view.x)
 end
end)

local index=0
function _update60()
 run_frame(function()
  index+=1
  local this=cases[index]
  if not this then
   printh("ok moves")
   extcmd("shutdown")
   return
  end
  this.work()
 end)
end
