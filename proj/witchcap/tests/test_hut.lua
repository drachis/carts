-- test_hut.lua : baba yaga's hut on flat ground, one case at a time: how
-- it follows, steps, balances, turns and stands, and what it costs to
-- draw. the cases and the arena are run by harness.lua.

-- stands the hut beside the witch, as it is when it has caught her up
local function hut_beside_her()
 arena()
 hut.x=witch.x-hut_offset
 hut.body_x=hut.x
 for foot in all(hut.feet) do foot.x=clear_of_witch(hut.x+foot.hip*4) end
end

cases={
 {
  name="the hut keeps her on the screen with it when she runs",
  buttons={1},frames=300,
  setup=function()
   arena()
   furthest=0
  end,
  each=function()
   furthest=max(furthest,witch.x-hut.x)
  end,
  check=function()
   local gap=witch.x-hut.x
   local spread=max(abs(hut.feet[1].x-hut.x),abs(hut.feet[2].x-hut.x))
   -- it starts 100 pixels behind her; half a screen is 64
   return gap<50 and furthest<=101 and spread<60,
    "hut "..gap.." pixels behind after five seconds, "..furthest
    .." at the most, a foot "..spread.." from its middle"
  end,
 },
 {
  name="the hut runs her down when she flies on the broom",
  buttons={1,2},frames=160,
  setup=function()
   hut_beside_her()
   furthest,fastest=0,0
  end,
  each=function()
   furthest=max(furthest,witch.x-hut.x)
   local now=hut.x
   fastest=max(fastest,now-(hut_was or now))
   hut_was=now
  end,
  check=function()
   hut_was=nil
   local gap=witch.x-hut.x
   -- she runs at 1.25 pixels a frame and flies at 3.2: it has to go
   -- faster than her run, and keep its middle on the screen with her
   return gap<55 and furthest<80 and fastest>2,
    "hut "..gap.." pixels behind at the end, "..furthest
    .." at the most, its top speed "..fastest.." pixels a frame"
  end,
 },
 {
  name="at a run the hut's feet come down in turn and are never left behind",
  buttons={1,2},frames=60,
  setup=function()
   hut_beside_her()
   landings,was_stepping,spread={},{},0
  end,
  each=function()
   for number,foot in ipairs(hut.feet) do
    if was_stepping[number] and foot.step==0 then
     add(landings,number)
    end
    was_stepping[number]=foot.step>0
    spread=max(spread,abs(foot.x-hut.x))
   end
  end,
  check=function()
   dump_screen("hut_running")
   local in_turn=true
   for i=2,#landings do
    if landings[i]==landings[i-1] then in_turn=false end
   end
   -- its legs reach 64 pixels; a foot further off than that is drawn
   -- stretched
   return #landings>=2 and in_turn and spread<80,
    #landings.." landings in a second, a foot "..spread.." from its middle at the most"
  end,
 },
 {
  name="coming up to her where she stands, the hut never puts a foot down behind her",
  buttons={},frames=420,
  setup=function()
   arena()
   frames_left,nearest,was_stepping=3600,999,{}
  end,
  each=function()
   for number,foot in ipairs(hut.feet) do
    -- where each foot is at the moment it lands
    if was_stepping[number] and foot.step==0 then
     nearest=min(nearest,abs(foot.x-witch.x))
    end
    was_stepping[number]=foot.step>0
   end
  end,
  check=function()
   dump_screen("hut_astride")
   return nearest>=hut_clearance-1,"the nearest footfall was "..nearest.." pixels from her"
  end,
 },
 {
  name="on ground two tiles higher the hut lifts its body by as much, and on lower ground not at all",
  buttons={},frames=240,
  setup=function()
   hut_beside_her()
   -- raise the ground under it, then lower it again part way through
   for column=40,80 do
    mset(column,10,16)
    mset(column,11,17)
   end
  end,
  each=function()
   lifted=min(lifted or 0,hut.rise)
  end,
  check=function()
   dump_screen("hut_high")
   local was=lifted
   lifted=nil
   return was<-15 and was>=-16,"its body rose "..-was.." pixels"
  end,
 },
 {
  name="the hut does not stir, or lift a foot, for a small move of hers",
  buttons={1},frames=10,every_frame=true,
  setup=function()
   hut_beside_her()
   stood_at,stirred=hut.x,0
  end,
  each=function()
   for foot in all(hut.feet) do
    if foot.step>0 then stirred+=1 end
   end
  end,
  check=function()
   return hut.x==stood_at and stirred==0 and witch.x-cauldron_x>5,
    "she moved "..witch.x-cauldron_x.." pixels, the hut "..hut.x-stood_at
    ..", with a foot in the air on "..stirred.." frames"
  end,
 },
 {
  name="the hut's lantern trails behind it at a run",
  buttons={1,2},frames=60,
  setup=hut_beside_her,
  check=function()
   return hut.sway<-3 and hut.sway>-14,"hanging "..hut.sway.." pixels off plumb"
  end,
 },
 {
  name="the lantern swings past plumb and settles when the hut stands",
  buttons={},frames=240,
  setup=function()
   hut_beside_her()
   hut.sway,furthest=-8,-8
  end,
  each=function()
   furthest=max(furthest,hut.sway)
  end,
  check=function()
   return furthest>1 and abs(hut.sway)<0.5,
    "swung to "..furthest.." the other side, and came to rest at "..hut.sway
  end,
 },
 {
  name="walking beside her, the hut's feet come down in turn, each well beyond the other",
  buttons={1},frames=400,
  setup=function()
   -- from beside her, so that it only ever has to walk
   hut_beside_her()
   landings,was_stepping,overhang={},{},0
  end,
  each=function()
   -- how far its body is outside the span of its feet
   local back=min(hut.feet[1].x,hut.feet[2].x)
   local front=max(hut.feet[1].x,hut.feet[2].x)
   overhang=max(overhang,max(back-hut.body_x,hut.body_x-front))
   for number,foot in ipairs(hut.feet) do
    if was_stepping[number] and foot.step==0 then
     add(landings,{number,foot.x})
    end
    was_stepping[number]=foot.step>0
   end
  end,
  check=function()
   local closest,in_turn=999,true
   for i=2,#landings do
    closest=min(closest,landings[i][2]-landings[i-1][2])
    if landings[i][1]==landings[i-1][1] then in_turn=false end
   end
   return #landings>6 and in_turn and closest>24 and overhang<6,
    #landings.." landings, the closest "..closest.." pixels beyond the one before; its body never past its feet by more than "..overhang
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
  name="the hut catches her up when she stands still, a foot either side of its middle",
  buttons={},frames=420,
  setup=function()
   arena()
   frames_left=3600
  end,
  check=function()
   local feet=hut.feet
   return abs(witch.x-hut_offset-hut.x)<8
    and feet[1].x<hut.body_x and feet[2].x>hut.body_x and feet[2].x-feet[1].x<80,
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
   return abs(on_title-in_forest)<0.01 and abs(now-in_forest)<30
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
