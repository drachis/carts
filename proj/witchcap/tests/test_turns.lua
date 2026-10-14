-- test_turns.lua : the hut turning, showing its front, catching up and
-- standing, its cost on the screen, coming in from the title, and its
-- walls meeting, one case at a time. (split from test_hut.lua when that
-- cart neared 8192 tokens.)

-- stands the hut beside the witch, as it is when it has caught her up
local function hut_beside_her()
 arena()
 hut.x=witch.x-hut_offset
 hut.body_x=hut.x
 for foot in all(hut.feet) do foot.x=clear_of_mushrooms(hut.x+foot.hip*4) end
end

-- the buttons of the back and forth case, changed as it goes, and the
-- places it goes to, from where she starts: a screen's width left, a
-- screen's width right, then ever shorter ways, and there she stands
local to_and_fro,turning_points={},split"-128,0,-64,-32,-48,-40"

cases={
 {
  name="on the title the hut walks, one foot out ahead and then the other past it (logged as title_legs lines)",
  buttons={},frames=300,
  setup=function()
   mode="title"
   reset_title()
   title_landings,passed_by,was_up=0,0,{}
  end,
  each=function()
   local a,b=hut.feet[1],hut.feet[2]
   printh("title_legs 0 "..witch.x.." "..hut.x.." "..hut.body_x.." "
    ..hut.turn.." "..a.x.." "..a.step.." "..b.x.." "..b.step)
   for number,foot in ipairs(hut.feet) do
    -- each landing, and whether it came down ahead of the other foot
    if was_up[number] and foot.step==0 then
     title_landings+=1
     if foot.x>hut.feet[3-number].x then passed_by+=1 end
    end
    was_up[number]=foot.step>0
   end
  end,
  check=function()
   return title_landings>4 and passed_by==title_landings,
    passed_by.." of "..title_landings.." steps came down past the other foot"
  end,
 },
 {
  name="walking back and forth: where the legs go (logged as legs lines for plot_legs.py)",
  buttons=to_and_fro,frames=660,
  setup=function()
   hut_beside_her()
   legs_frame,both_up,leg,legs_start=0,0,1,witch.x
   -- mushrooms along the way, which its feet must keep clear of
   for place in all(turning_points) do
    add(mushrooms,{x=witch.x+place+4,y=96,kind=1})
   end
   resteps,last_lander,was_up=0,0,{}
  end,
  each=function()
   legs_frame+=1
   local point=turning_points[leg]
   to_and_fro[1]=nil
   if point then
    local way=sgn(legs_start+point-witch.x)
    to_and_fro[1]=way<0 and 0 or 1
    -- on to the next once she is there
    if abs(legs_start+point-witch.x)<2 then leg+=1 end
   end
   local a,b=hut.feet[1],hut.feet[2]
   if a.step>0 and b.step>0 then both_up+=1 end
   -- a foot that lands and then steps again before the other has, is a
   -- foot put down in the wrong place and moved
   for number,foot in ipairs(hut.feet) do
    if was_up[number] and foot.step==0 then
     if last_lander==number and to_and_fro[1] then
      resteps+=1
     end
     last_lander=number
    end
    was_up[number]=foot.step>0
   end
   printh("legs "..legs_frame.." "..witch.x.." "..hut.x.." "..hut.body_x.." "
    ..hut.turn.." "..a.x.." "..a.step.." "..b.x.." "..b.step)
  end,
  check=function()
   return both_up==0 and resteps==0,"both feet were off the ground on "..both_up
    .." frames; a foot stepped twice running "..resteps.." times"
  end,
 },
 {
  name="the hut turns to face the way it walks",
  buttons={0},frames=200,
  setup=arena,
  check=function()
   dump_screen("hut_left")
   return hut.facing==-1 and hut.turn<-0.9,
    "facing "..hut.facing..", turned "..hut.turn
  end,
 },
 {
  name="the hut shows its front in the middle of a turn",
  buttons={},frames=2,every_frame=true,
  setup=function()
   hut_beside_her()
   hut.turn=-0.1
  end,
  check=function()
   dump_screen("hut_front")
   return abs(hut.turn)<0.4,"turned "..hut.turn
  end,
 },
 {
  name="the hut catches her up when she stands still, its feet apart and under it",
  buttons={},frames=420,
  setup=function()
   arena()
   frames_left=3600
  end,
  check=function()
   -- (its front foot would stand where she is, and is kept clear of
   -- her, so it may be just behind its middle)
   local feet=hut.feet
   return abs(witch.x-hut_offset-hut.x)<8
    -- (either foot may be the left one: the legs are drawn by which foot
    -- is further left)
    and min(feet[1].x,feet[2].x)<hut.body_x and max(feet[1].x,feet[2].x)>hut.body_x-8
    and abs(feet[2].x-feet[1].x)>16 and abs(feet[2].x-feet[1].x)<80,
    "hut "..witch.x-hut.x.." pixels from her, feet at "..feet[1].x-hut.body_x
    .." and "..feet[2].x-hut.body_x.." from its body"
  end,
 },
 {
  name="the game holds 60 frames a second with the hut on the screen",
  buttons={},frames=60,every_frame=true,
  setup=hut_beside_her,
  check=function()
   dump_screen("hut")
   return stat(7)==60,stat(7).." frames a second, cpu "..frame_cpu
  end,
 },
 {
  name="from the title the hut is where it was on the screen, and the ground ripples out from her into its shape",
  buttons={},frames=100,every_frame=true,
  setup=function()
   level,unlocked=5,5
   reset_title()
   on_title=hut.body_x-(witch.x-title_view)
   start_run("title")
   in_forest=hut.body_x-(witch.x-64)
   -- somewhere near her that is not level with the clearing
   uneven=nil
   for x=witch.x-120,witch.x+120,8 do
    if ground_top(x)!=clearing_row*8 then uneven=x end
   end
   level_at_first=uneven and unsettled(uneven)+ground_top(uneven)
  end,
  each=function()
   if intro==25 then dump_screen("ripple_in") end
  end,
  check=function()
   -- and it stops beside her: it does not stride off or turn about
   local now=hut.body_x-(witch.x-64)
   return abs(on_title-in_forest)<0.01 and abs(now-(64-hut_offset))<hut_lazy+4
    and hut.facing==1 and uneven
    and level_at_first==clearing_row*8 and unsettled(uneven)==0,
    "the hut at "..on_title.." on the title, "..in_forest
    .." in the forest and "..now.." when it had stopped; ground at "..tostr(uneven).." began at height "
    ..tostr(level_at_first).." and is now "..tostr(uneven and unsettled(uneven))
    .." out of place"
  end,
 },
 {
  name="the hut's walls meet: no sky shows between its side and its front",
  buttons={},frames=2,every_frame=true,
  setup=hut_beside_her,
  check=function()
   -- along a row of logs, from the middle of the side to the middle of
   -- the front, counting pixels of sky or of the black behind it
   local gaps,where=0,""
   for x=hut.body_x-witch.x+64-14,hut.body_x-witch.x+64+28 do
    if pget(x,46)<2 then
     gaps+=1
     where..=" "..flr(x)
    end
   end
   return gaps==0,gaps.." pixels of sky in the wall at x"..where
    ..", the join being at "..flr(hut.body_x-witch.x+64+7)
  end,
 },
}
