-- hut.lua : baba yaga's hut, a giant in the backdrop that keeps up with
-- the witch on chicken legs. it is taller than the screen: its roof is
-- off the top, and what shows is its eave, its walls, its door and its
-- legs. it touches nothing; it is only company.
--
-- hut.x is its middle, in world pixels. it heads for the witch at a
-- speed that grows with how far ahead she is: a walk of hut_speed when
-- she is near, up to a run of hut_run, which is faster than her broom.
--
-- a foot stays planted while the hut goes over it. the foot behind lifts
-- once the other is planted and the hut has settled onto it, swings
-- through slowly (hut_step_frames at a walk, 14 flat out) and comes down
-- as far ahead of where the middle will be as the other is behind it.
-- so the feet go in turn, one always holding the hut up and a foot
-- nearly always on its way. foot.step counts a step's frames down from
-- foot.frames.
--
-- hut.facing is 1 or -1, the way it last walked. hut.turn follows it from
-- one to the other in two thirds of a second.
--
-- the hut is a box seen from three quarters on: its long side, and at
-- the end it is walking towards, its front, with the door and the skull,
-- narrowed by the angle. as it turns the front widens and the side
-- narrows, until at the middle of the turn the front is flat to the
-- camera; then the other side opens out behind it. the knees bend by as
-- much as turn, so they swing through straight as it comes round.
--
-- a leg is a thigh and a shank, each `hut_bone` pixels long, meeting at a
-- knee worked out from where the hip and the ankle are. they are drawn
-- solid, as rows of filled circles (draw_limb), so that nothing can show
-- through them and nothing shimmers when they move.

function reset_hut()
 hut={x=cauldron_x-100,facing=1,turn=1,feet={},settle=0,her_pace=0,still=0}
 hut.body_x=hut.x
 -- how far its lantern hangs off plumb, in pixels, and how fast that
 -- is changing
 hut.sway,hut.sway_speed=0,0
 -- how far its body is lifted for the ground it stands on: 0 or less
 hut.rise=0
 -- how fast it is going, and whether it has set off after her
 hut.walk,hut.going=0
 -- the puffs of its chimney's smoke, each in the world where it was let
 -- go, and where the chimney's top was when last drawn
 hut.smoke,hut.chimney_x,hut.chimney_y={},hut.x,0
 -- it stands with one foot ahead of the other
 for number=1,2 do
  local side=number*2-3
  add(hut.feet,{
   x=hut.x+side*hut_hips*4,hip=side*hut_hips,step=0,frames=hut_step_frames,
  })
 end
end

function update_hut()
 -- it keeps the witch in the middle of itself: the further she gets
 -- ahead the faster it goes, from a walk up to a run that outpaces her
 -- broom, so it is never off the screen for long
 -- (a little to her left of the middle, which leaves the moon clear of
 -- its wall when it stands)
 -- it is lazy about it. it does not stir for a small move of hers: it
 -- sets off only when she is hut_lazy pixels from where it would stand,
 -- and then keeps going until it is there. and it gathers and loses its
 -- speed over a few frames, so its feet are not for ever shuffling.
 local away=witch.x-hut_offset-hut.x
 if abs(away)>hut_lazy then
  hut.going=true
 elseif abs(away)<3 then
  hut.going=false
 end
 -- it is a giant, and heavy: it takes a good while to get up to speed,
 -- unless it is being left behind, when it surges after her; it slows
 -- sooner, so as to come to a stop where it means to. it turns about
 -- only once it is truly walking the other way, and then slowly, over
 -- a second and a half.
 -- and it goes no faster than it must to keep up with how fast she is
 -- going: when she dawdles, even on her broom, so does it
 hut.her_pace+=(abs(witch.x-(hut.seen_x or witch.x))-hut.her_pace)/10
 -- and how many frames she has stood still
 hut.still=witch.x==hut.seen_x and hut.still+1 or 0
 hut.seen_x=witch.x
 local fastest=min(hut_run,max(hut_speed,hut.her_pace*1.3+0.4))
 local want=hut.going and mid(-fastest,away/hut_keenness,fastest) or 0
 hut.walk+=(want-hut.walk)/(abs(want)<abs(hut.walk) and 8 or max(16-abs(away)/4,3))
 -- and it moves in heaves: as each foot comes down it all but stops for
 -- a moment, settling its weight onto it, before it pushes on again.
 -- (it does not have to keep exactly in step with her for that; it
 -- makes the time up between footfalls.)
 -- and while it is turning about it hardly moves: it turns on the spot,
 -- shuffling its feet round, and then sets off the new way.
 hut.settle=max(hut.settle-1)
 -- (and how long since a foot came down)
 hut.since=(hut.since or 0)+1
 local walk=hut.walk*(1-hut.settle/16)*(1-abs(hut.facing-hut.turn)*0.4)
 hut.x+=walk
 if abs(hut.walk)>0.7 then hut.facing=sgn(hut.walk) end
 hut.turn+=mid(-0.022,hut.facing-hut.turn,0.022)
 -- the lantern is a weight on a chain: it trails behind by as much as
 -- the hut is moving, and is pulled towards that place like a spring,
 -- so that it swings past and back whenever the hut changes speed
 hut.sway_speed=(hut.sway_speed+(-walk*lantern_trail-hut.sway)*0.04)*0.94
 hut.sway+=hut.sway_speed
 -- how much of a run it is in, from 0 at a walk to 1 flat out. running,
 -- its strides are longer and its steps quicker.
 local running=mid(0,(abs(hut.walk)-hut_speed)/(hut_run-hut_speed),1)
 local step_frames,way=flr(hut_step_frames-running*(hut_step_frames-14)),sgn(hut.walk)
 for number,foot in ipairs(hut.feet) do
  local other=hut.feet[3-number]
  -- where this foot belongs when the hut is standing, and how far it is
  -- behind the middle, and the other foot, the way the hut is going
  -- (its own place, or, better, as far the other side of the middle as
  -- the other foot is, so that its weight is between them, if that is
  -- not too close or too far. where she is has nothing to do with it: a
  -- planted foot never moves because she has come near it, or it would
  -- seem to weigh nothing. she is kept clear only of where a foot is
  -- about to be put down.)
  local standing_x,mirror=hut.x+foot.hip*4,2*hut.x-other.x
  if abs(mirror-hut.x)<40 and abs(mirror-other.x)>16 then standing_x=mirror end
  local behind=(hut.x-foot.x)*way
  if foot.step>0 then
   -- a swinging foot goes where the hut goes, and hurries if the hut has
   -- picked up its pace since it lifted. (but where it is to land was
   -- chosen when it lifted, and is never changed in the air but for
   -- that.)
   foot.to_x+=walk
   local steps_left=1+running*2
   foot.x+=(foot.to_x-foot.x)*min(steps_left/foot.step,1)
   foot.step=max(foot.step-steps_left)
   -- every footfall jolts the lantern forward on its chain, and the hut
   -- settles onto the foot
   if foot.step==0 then
    hut.sway_speed+=hut.facing*0.5
    -- (less at a run, and not at all flat out)
    hut.settle=6*(1-running)
    hut.last_foot,hut.since=number,0
   end
  elseif other.step>0 or hut.settle>0 then
   -- a foot lifts only while the other is planted and holding the hut
   -- up, never both at once, and not until its weight has settled
  elseif abs(hut.walk)>0.2 and number!=hut.last_foot and behind>=-8 then
   -- (and walking, the feet take turns, even as it turns about: the
   -- foot that has just come down is not lifted again, which looked
   -- like a foot put down wrong and moved. the other waits until the
   -- middle is over it or past it.)
   -- the foot behind lifts as soon as the hut has settled onto the
   -- other, and swings slowly through, past it, to come down as far
   -- ahead of where the middle will be as the other is behind it then,
   -- its weight between them: one foot out in front, the hut moving on
   -- over it, the other drawn up from behind and on ahead to catch it,
   -- and so on, a foot always on its way. the slower it goes, the
   -- longer each swing, so its strides stay long. (a step that would
   -- come down on her goes on past her, not short.)
   foot.step,foot.frames=step_frames,step_frames
   -- (where the middle will be, if it keeps up half its pace: it may
   -- well be slowing to turn)
   local middle=hut.x+walk*step_frames/2
   -- (and never more than 24 ahead, 48 flat out, as it may be when the
   -- other foot was left far behind by a change of pace)
   local to_x=middle+way*mid(12,(middle-other.x)*way,24+24*running)
   -- where it lands is worked out once, here, to be right: if the hut is
   -- coming to a stop, it is the foot's place to stand, so that it does
   -- not have to be moved again; and never within 12 of the other foot
   if not hut.going then to_x=standing_x end
   if abs(to_x-other.x)<12 then to_x=other.x+way*12 end
   foot.to_x=to_x
  else
   -- stopped, it brings its feet back under itself; and once she has
   -- stood still at a mushroom for two seconds, a foot that is behind
   -- the mushroom, hiding it, steps calmly off it
   local off_it=clear_of_mushrooms(foot.x,standing_x)
   if hut.still>120 and off_it!=foot.x then standing_x=off_it end
   if not hut.going and abs(hut.walk)<0.2 and abs(foot.x-standing_x)>12
    and (number!=hut.last_foot or hut.since>40) then
    foot.step,foot.frames=24,24
    foot.to_x=standing_x
   end
  end
 end
 -- the body goes steadily on where the hut is going, driven by the legs
 -- behind it; it does not lurch from foot to foot
 local first,second=hut.feet[1],hut.feet[2]
 hut.body_x+=(hut.x-hut.body_x)/4
 -- where the ground under its feet is higher than the clearing's, it
 -- lifts its body by as much and keeps its legs their length; it does
 -- not crouch to stay on the screen. over lower ground it stays put.
 local ground=(ground_top(first.x)+ground_top(second.x))/2
 hut.rise+=(min(ground-clearing_row*8,0)-hut.rise)/16
 -- a puff of smoke from the chimney every third of a second, which
 -- rises slowly and drifts lazily on the air, whatever the hut does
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

-- a limb from one joint to another, solid: a row of filled circles close
-- enough to run together, shrinking from one radius to the other. it is
-- drawn twice, first in `edge` and then a pixel smaller in `colour`,
-- which leaves it a dark outline.
function draw_limb(x0,y0,x1,y1,from_radius,to_radius,colour,edge)
 for pass=0,1 do
  for share=0,1,0.05 do
   circfill(x0+(x1-x0)*share,y0+(y1-y0)*share,
    from_radius+(to_radius-from_radius)*share-pass,
    pass==0 and edge or colour)
  end
 end
end

-- a place for a foot that is not behind the mushroom the witch is
-- standing at: a pink foot behind it would make it hard to read. a place
-- within hut_clearance of it is moved out to that distance, towards
-- `from`. only the mushroom she is at counts, and only once she has
-- stood there a while (update_hut): feet come down on mushrooms freely
-- as the hut walks, or a forest thick with them would have it striding
-- far out to find room. (not on the title, where there are none.)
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

-- in a forest the hut stands on the forest's ground. away from one (the
-- title), `ground_y` is a level line for its feet.
function draw_hut(camera_x,ground_y)
 local x,turn=hut.body_x-camera_x,hut.turn
 local flipped,square=turn<0,abs(turn)
 -- the floor of the hut, which lifts as it turns and settles onto each
 -- footfall. it does not float: it hangs off its planted legs, which cannot
 -- stretch. over a planted foot its body is at its height; as it goes on
 -- past the foot, the leg slants and the body comes down with it, as
 -- far as the leg makes it, and rises again over the next. (each leg,
 -- bearing weight, is taken as 44 long, its hip 30 above its ankle.)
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
  -- a stepping foot is lifted, low, in an arc
  local ankle_y=(ground_y or ground_top(foot.x)+view_drop)-16
   +sin(foot.step/foot.frames/2)*8
  -- from the side one hip is just behind the other; from the front
  -- they are apart, and then the leg of the foot further left is the
  -- left one, so that the legs never cross as it turns
  local side=foot.x==other.x and number*2-3 or sgn(foot.x-other.x)
  local hip_x,hip_y=x+foot.hip*square+side*15*(1-square),floor_y-4
  local dx,dy=foot_x-hip_x,ankle_y-hip_y
  local distance=sqrt(dx*dx+dy*dy)
  -- the knee stands off the line from hip to ankle by what the two
  -- bones have to spare, and bends backwards, as a hen's does
  local half=min(distance/2,hut_bone)
  local bend=sqrt(hut_bone*hut_bone-half*half)*turn
  local knee_x,knee_y=hip_x+dx/2-dy/distance*bend,hip_y+dy/2+dx/distance*bend
  -- a pink shank with a knob of a knee, and over it a thick brown
  -- thigh, feathered to a ragged hem at the knee
  draw_limb(knee_x,knee_y,foot_x,ankle_y+2,4,3,14,2)
  draw_limb(hip_x,hip_y,knee_x,knee_y,hut_thigh,6,4,2)
  for feather=-1,1 do
   line(knee_x+feather*4,knee_y,knee_x+feather*6,knee_y+7,4)
  end
  -- its toes: spread on the ground, half curled as it lifts and as it
  -- comes down, clenched in the air between. the three pictures are one
  -- under another, and the ankle is 13 pixels in from the heel.
  local through=foot.step/foot.frames
  local toes=0
  if through>0 then
   toes=(through>0.25 and through<0.75) and 16 or 8
  end
  sspr(96,64+toes,16,8,foot_x-(flipped and 19 or 13),ankle_y,32,16,flipped)
 end
 -- the body: its side, as wide as the turn leaves it, and its front,
 -- which is narrow at three quarters and full width when it faces the
 -- camera. the front is at the end the hut is walking towards.
 -- it is nearly square: 42 along the side, with one window, and 48
 -- across the front
 local side_width,front_width=42*square,48-20*square
 local left=x-(side_width+front_width)/2
 local side_x,front_x=left,left+side_width
 if flipped then
  side_x,front_x=left+front_width,left
 end
 local top_y,eave_y,reach=floor_y-50,floor_y-28,(side_width+front_width)/2+4
 -- the far end of its side wall, its back
 local back_x=flipped and side_x+side_width or side_x
 -- a hen's tail, behind it all: a fan of brown feathers rising from its
 -- back, swaying as it goes
 for feather=0,2 do
  draw_limb(back_x,eave_y,back_x-turn*(10+feather*5)+sin(t()/2+feather/5)*2,
   top_y-4+feather*9,4,1.5,feather==1 and 2 or 4,2)
 end
 -- a crooked stone chimney over the back: four courses of stones, each
 -- set a little further over than the one below, leaning back. it is
 -- on the far slope of the roof when the hut faces left, and drawn
 -- before it, so that only its top shows over the ridge; facing right,
 -- it is on the near slope.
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
 -- its smoke leaves the chimney's top and is then in the world, not on
 -- the hut (update_hut): it hangs where it was let go and drifts
 hut.chimney_x,hut.chimney_y=chimney_x-turn*4.5+camera_x,top_y-12
 for puff in all(hut.smoke) do
  local age=puff.age/smoke_frames
  circfill(puff.x-camera_x,puff.y,1+age*4,age<0.4 and 7 or age<0.8 and 6 or 13)
 end
 -- the walls. each wall's picture has three columns at its ends that are
 -- empty on some row; the ends that meet are left off, so that the walls
 -- join at the corner with no gap.
 sspr(0,64,33,20,side_x,floor_y-40,side_width,40,flipped)
 sspr(51,64,29,20,front_x,floor_y-40,front_width,40,flipped)
 -- over them its roof: one great thatch of straw, wider as it comes
 -- down and overhanging the walls, that covers their tops. its strands
 -- run the whole way from the ridge to the eave, fanning out, dark and
 -- pale, and end raggedly. (no
 -- orange or yellow in it: on the title only those, and white, show
 -- through the black.)
 -- it is a hut of one storey: the eave comes down to just over the
 -- windows, and above them there is only roof and chimney
 -- it is low and broad, a long ridge with rounded shoulders
 for y=top_y,eave_y do
  local half=reach*(0.6+0.4*sqrt((y-top_y)/22))
  rectfill(x-half,y,x+half,y,4)
 end
 for strand=-14,14 do
  line(x+strand*reach*0.6/14,top_y,x+strand*reach/14,eave_y+strand*7%4,
   strand*7%5==0 and 15 or strand%2==0 and 2 or 5)
 end
 if not flipped then chimney() end
 -- its lantern, carried out in front as an angler fish carries its
 -- light: a wooden prow juts from the front wall, with a brace under it
 -- like the bracket of a tavern sign, and an iron lantern hangs from its
 -- tip on a chain. forward is the way the front faces, so at three
 -- quarters the prow sticks out ahead of the hut, and as the front comes
 -- round to the camera it draws in until the lantern hangs over the door.
 local root_x=front_x+front_width/2
 local tip_x,tip_y=root_x+turn*lantern_reach,floor_y-43
 draw_limb(root_x,floor_y-22,root_x+turn*lantern_reach*0.6,floor_y-38,1.5,1.5,4,2)
 draw_limb(root_x,floor_y-31,tip_x,tip_y,3,2,4,2)
 local lamp_x,lamp_y=tip_x+hut.sway,tip_y+lantern_chain-abs(hut.sway)/3
 for link=0,1,0.25 do
  pset(tip_x+(lamp_x-tip_x)*link,tip_y+(lamp_y-tip_y)*link,6)
 end
 -- its light is the amber of the hut's windows: a halo of every other
 -- pixel that breathes, and behind the panes a flame that flickers
 -- between white and yellow
 fillp(0x5a5a.8)
 circfill(lamp_x,lamp_y+8,8+sin(t()*2),9)
 fillp()
 if t()*10%4<1 then pal(7,10) end
 sspr(112,64,11,19,lamp_x-5,lamp_y,11,19)
 pal(7,7)
 -- and the lantern is its head. of its two arched panes only the one on
 -- the side it faces is lit, an eye; the other is iron. face on, in the
 -- middle of a turn, both are dark, and the other eye opens as it comes
 -- round. a little beak juts from the side it faces.
 for pane=-1,1,2 do
  if pane*turn<0.3 then
   rectfill(lamp_x+pane*2-1,lamp_y+5,lamp_x+pane*2+1,lamp_y+9,5)
  end
 end
 local beak_x,beak_y=lamp_x+turn*5,lamp_y+11
 line(beak_x,beak_y-1,beak_x+turn*4,beak_y,9)
 line(beak_x,beak_y+1,beak_x+turn*3,beak_y,9)
end
