-- test_turns.lua : the hut turning, showing its front, catching up and
-- standing, its cost on the screen, coming in from the title, and its
-- walls meeting, one case at a time. (split from test_hut.lua when that
-- cart neared 8192 tokens.)

-- stands the hut beside the witch, as it is when it has caught her up
local function hut_beside_her()
 arena()
 hut.x=witch.x-hut_offset
 hut.body_x=hut.x
 for foot in all(hut.feet) do foot.x=clear_of_witch(hut.x+foot.hip*4) end
end

cases={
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
    and feet[1].x<hut.body_x and feet[2].x>hut.body_x-8
    and feet[2].x-feet[1].x>16 and feet[2].x-feet[1].x<80,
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
    ..", the join being at "..flr(hut.body_x-witch.x+64+14)
  end,
 },
}
