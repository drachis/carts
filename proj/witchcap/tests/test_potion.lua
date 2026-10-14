-- test_potion.lua : poison and the trip, and the recipe's rules, one case
-- at a time on flat ground with only what the case needs. the cases and
-- the arena are run by harness.lua. (these were in test_witch.lua until
-- that cart, which is the whole game and its tests together, passed
-- pico-8's 8192 tokens and would not load.)

cases={
 {
  name="the trip moves nothing: no pixel leaves its place, even at four doses",
  buttons={},frames=60,every_frame=true,
  setup=function()
   arena()
   witch.poison,witch.dose=poison_frames,4
   -- the hut out of the way, where it cannot reach her in a second
   hut.x-=300
   hut.body_x=hut.x
   for foot in all(hut.feet) do foot.x-=300 end
   moved,in_place=0,0
  end,
  each=function()
   -- the band of her hat is yellow, and the trip only ever makes a pale
   -- colour another pale colour (white, yellow, pink, peach, light
   -- grey), and the sky either side of it never one. standing, it is at
   -- 61, 62 and 64 to 66 on row 94. a pale pixel beside those is the
   -- band moved; a pale pixel at 61 is the band where it should be.
   local pale={[6]=true,[7]=true,[10]=true,[14]=true,[15]=true}
   for x in all{58,59,60,67,68,69} do
    if pale[pget(x,94)] then moved+=1 end
   end
   if pale[pget(61,94)] then in_place+=1 end
  end,
  check=function()
   return moved==0 and in_place>55,
    "the band of her hat was seen out of place "..moved
    .." times in 60 frames, and in its place on "..in_place
  end,
 },
 {
  name="the trip turns the colours of the world in bands about her, and leaves the status bar alone",
  buttons={},frames=120,every_frame=true,
  setup=function()
   arena()
   witch.poison,witch.dose=poison_frames,6
   banded,bar_changed=0,0
  end,
  each=function()
   -- places in the earth near her, each with another 56 pixels further
   -- off at the same place in the earth's pattern, so the same colour
   -- unless a ring is passing over the nearer one
   local ringed
   for x=66,90 do
    if pget(x,113)!=pget(x-56,113) then ringed=true end
   end
   if ringed then banded+=1 end
   -- and the black of the status bar, which nothing may recolour
   if pget(64,119)!=0 then bar_changed+=1 end
  end,
  check=function()
   dump_screen("trip_bands")
   return banded>40 and bar_changed==0,
    "near and far earth differed in colour on "..banded
    .." frames of 120; the status bar was recoloured on "..bar_changed
  end,
 },
 {
  name="unpoisoned, the world's colours are left alone",
  buttons={},frames=60,every_frame=true,
  setup=function()
   arena()
   banded=0
  end,
  each=function()
   if pget(66,113)!=pget(122,113) then banded+=1 end
  end,
  check=function()
   return banded==0,"near and far earth differed in colour on "..banded.." frames of 60"
  end,
 },
 {
  name="the deepest trip, in a real forest, still holds 60 frames a second",
  buttons={},frames=90,every_frame=true,
  setup=function()
   -- not the bare arena: a level 5 forest with all its mushrooms, the
   -- hut beside her, and the trip at its height at nine doses
   level,unlocked=5,5
   start_run()
   hut.x=witch.x-hut_offset
   hut.body_x=hut.x
   for foot in all(hut.feet) do foot.x=clear_of_witch(hut.x+foot.hip*4) end
   witch.dose,witch.poison=9,poison_frames-30
   busiest=0
  end,
  each=function()
   busiest=max(busiest,frame_cpu)
  end,
  check=function()
   dump_screen("trip_deep")
   -- under 0.85, to leave room for sparks and whatever else is going on
   return stat(7)==60 and busiest<0.85,
    stat(7).." frames a second, cpu "..busiest.." at the most"
  end,
 },
 {
  name="picking a right mushroom does not clear the poison or the dose",
  buttons={},frames=1,
  setup=function()
   arena()
   recipe={{kind=1,state=0}}
   witch.x=300
   grow(6)
   pick_mushroom()
   grow(7)
   pick_mushroom()
   witch.poison=100
   grow(1)
   pick_mushroom()
  end,
  check=function()
   return witch.poison>=99 and witch.dose==2 and recipe[1].state==1,
    "poison "..witch.poison..", dose "..witch.dose..", slot "..recipe[1].state
  end,
 },
 {
  name="a wrong mushroom on top of another is a bigger dose, and a later one is not",
  buttons={},frames=1,
  setup=function()
   arena()
   recipe={{kind=1,state=0}}
   witch.x=300
   doses=""
   -- three in a row, then one after the poison has worn off
   for bite=1,4 do
    if bite==4 then witch.poison=0 end
    grow(6)
    pick_mushroom()
    doses..=witch.dose
    if bite==3 then third_lasts=witch.poison end
   end
  end,
  check=function()
   -- and every dose stays in her the same eleven seconds
   return doses=="1231" and third_lasts==660 and witch.poison==659,
    "the doses went "..doses..", the third lasting "..third_lasts.." frames"
  end,
 },
 {
  name="another wrong mushroom deepens the ripples and never starts them again",
  buttons={},frames=240,
  setup=function()
   arena()
   recipe={{kind=1,state=0}}
   grow(6)
   pick_mushroom()
   weakest,after_first=99
  end,
  each=function()
   -- two seconds in, with the ripples at their height, a second one
   if not after_first and witch.poison<=poison_frames-120 then
    after_first=aura
    grow(6)
    pick_mushroom()
   end
   if after_first then weakest=min(weakest,aura) end
  end,
  check=function()
   return after_first>0.7 and weakest>=after_first and aura>1.5,
    "ripples at "..after_first.." before the second, never under "..weakest
    .." after it, and "..aura.." two seconds on"
  end,
 },
 {
  name="ten seconds after a wrong mushroom she feels nothing, but another is a second dose",
  buttons={},frames=600,
  setup=function()
   arena()
   recipe={{kind=1,state=0}}
   grow(6)
   pick_mushroom()
  end,
  check=function()
   local felt,left=witch.trip,witch.poison
   grow(6)
   pick_mushroom()
   return felt==0 and left==60 and witch.dose==2,
    "felt "..felt.." with "..left.." frames of poison left; the next was dose "..witch.dose
  end,
 },
 {
  name="eleven seconds after a wrong mushroom she is clean, and another is a first dose",
  buttons={},frames=661,
  setup=function()
   arena()
   recipe={{kind=1,state=0}}
   grow(6)
   pick_mushroom()
   grow(6)
   pick_mushroom()
  end,
  check=function()
   local left=witch.poison
   grow(6)
   pick_mushroom()
   return left==0 and witch.dose==1,
    left.." frames of poison left; the next was dose "..witch.dose
  end,
 },
 {
  name="at five doses the mushrooms are still themselves to look at",
  buttons={},frames=1,
  setup=function()
   arena()
   witch.poison,witch.dose=poison_frames,5
  end,
  check=function()
   -- draw_forest shows a mushroom as another only when this is so
   return not (witch.trip>0 and witch.dose>5),"dose "..witch.dose
  end,
 },
 {
  name="at six doses a mushroom looks like others, and a right one picked then poisons her and is left growing",
  buttons={},frames=40,every_frame=true,
  setup=function()
   arena()
   recipe={{kind=1,state=0}}
   -- a row of redcaps to look at in the screenshot, and one at her feet
   for place=1,4 do
    add(mushrooms,{x=witch.x+20+place*10,y=96,kind=1})
   end
   grow(1)
   witch.poison,witch.dose=poison_frames,6
  end,
  check=function()
   dump_screen("shape_shift")
   local still_redcaps=true
   for mushroom in all(mushrooms) do
    if mushroom.kind!=1 then still_redcaps=false end
   end
   local growing=#mushrooms
   pick_mushroom()
   return still_redcaps and recipe[1].state==0 and witch.dose==7
    and #mushrooms==growing,
    "all still redcaps "..tostr(still_redcaps)..", slot "..recipe[1].state
    ..", dose "..witch.dose..", "..#mushrooms.." of "..growing.." still growing"
  end,
 },
 {
  name="at eight doses she goes at a third of her speed",
  buttons={1},frames=60,
  setup=function()
   arena()
   recipe={{kind=1,state=0}}
   for bite=1,8 do
    grow(6)
    pick_mushroom()
   end
  end,
  check=function()
   -- unpoisoned she goes 70 pixels in a second
   local went=witch.x-cauldron_x
   return witch.dose==8 and went>18 and went<30,
    "dose "..witch.dose..", went "..went.." pixels in a second"
  end,
 },
 {
  name="at nine doses she sits down: she cannot walk, jump, fly or pick",
  buttons={1,2,4,5},frames=120,every_frame=true,
  setup=function()
   arena()
   recipe={{kind=1,state=0}}
   for bite=1,9 do
    grow(6)
    pick_mushroom()
   end
   -- something she would pick if she could
   grow(1)
  end,
  check=function()
   dump_screen("sat_down")
   local went=witch.x-cauldron_x
   return witch.sat and went==0 and highest==96 and witch.flying==0 and #mushrooms==1,
    "sat "..tostr(witch.sat)..", went "..went..", rose "..96-highest
    ..", "..#mushrooms.." mushroom still growing"
  end,
 },
 {
  name="five seconds after nine doses she gets up and goes on, still poisoned",
  buttons={1},frames=60,
  setup=function()
   arena()
   witch.dose,witch.poison=9,poison_frames-sit_frames
  end,
  check=function()
   local went=witch.x-cauldron_x
   return not witch.sat and went>25 and witch.poison>0,
    "sat "..tostr(witch.sat)..", went "..went.." pixels in a second"
  end,
 },
 {
  name="picks what the recipe wants into the basket, unharmed",
  buttons={},frames=1,
  setup=function()
   arena()
   recipe={{kind=1,state=0},{kind=5,state=0}}
   witch.x=300
   grow(1)
   pick_mushroom()
  end,
  check=function()
   return recipe[1].state==1 and recipe[2].state==0 and #mushrooms==0
    and witch.poison==0,
    "slot state "..recipe[1].state..", "..#mushrooms.." left growing, poison "..witch.poison
  end,
 },
 {
  name="a lookalike poisons her, spoils nothing, and sets the mushrooms dancing three times as fast",
  buttons={},frames=30,
  setup=function()
   arena()
   recipe={{kind=1,state=2},{kind=5,state=1},{kind=9,state=1}}
   witch.x=300
   grow(6)
   pick_mushroom()
   dance=0
  end,
  check=function()
   -- thirty frames is one beat of the dance unpoisoned, and three poisoned
   return witch.poison>0 and recipe[1].state==2 and recipe[2].state==1
    and recipe[3].state==1 and #mushrooms==0 and dance>2.8 and dance<3.1,
    "poison "..witch.poison..", slots "..recipe[1].state..recipe[2].state..recipe[3].state
    ..", "..dance.." beats danced in half a second"
  end,
 },
 {
  name="at the pot the basket takes to the air, and the potion waits for it",
  buttons={},frames=20,
  setup=function()
   arena()
   recipe={{kind=1,state=1},{kind=5,state=1},{kind=9,state=1}}
  end,
  check=function()
   dump_screen("deposit")
   return mode=="play" and recipe[1].state==3 and #flights==3,
    "mode "..mode..", "..#flights.." in the air"
  end,
 },
 {
  name="the potion is brewed when the last mushroom lands in the pot",
  buttons={},frames=60,
  setup=function()
   arena()
   recipe={{kind=1,state=1},{kind=5,state=1}}
  end,
  check=function()
   return mode=="brewed" and recipe[2].state==2 and run_frames>30,
    "mode "..mode.." after "..run_frames.." frames"
  end,
 },
 {
  name="brewing the highest level unlocked unlocks the next, and x goes on to it",
  buttons={5},frames=260,
  setup=function()
   arena()
   level,unlocked=2,2
   recipe={{kind=1,state=1}}
  end,
  check=function()
   return unlocked==3 and level==3 and mode=="play" and #recipe==level_wanted[3],
    "level "..level.." of "..unlocked..", mode "..mode..", a recipe of "..#recipe
  end,
 },
 {
  name="after a failure, down picks a lower level and never goes below the first",
  buttons={3},frames=20,
  setup=function()
   arena()
   level,unlocked=3,4
   frames_left=1
  end,
  check=function()
   return mode=="cold" and level==1,"mode "..mode..", level "..level
  end,
 },
 {
  name="after a failure, up stops at the highest level unlocked, and x plays it",
  buttons={2,5},frames=60,
  setup=function()
   arena()
   level,unlocked=1,4
   frames_left=1
  end,
  check=function()
   return mode=="play" and level==4 and #recipe==level_wanted[4],
    "mode "..mode..", level "..level..", a recipe of "..#recipe
  end,
 },
 {
  name="an unfinished recipe goes cold when the time runs out",
  buttons={},frames=3,
  setup=function()
   arena()
   frames_left=2
  end,
  check=function()
   return mode=="cold","mode "..mode
  end,
 },
}
