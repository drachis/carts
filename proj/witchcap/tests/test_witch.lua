-- test_witch.lua : the witch's movement and the recipe's rules, one case
-- at a time on flat ground with only what the case needs. each case holds
-- some buttons for a number of frames and then checks where that left her.
-- the cases and the arena are run by harness.lua.

cases={
 {
  name="climbs a ledge three tiles high",
  buttons={1,4},frames=120,
  setup=function() ledge(9) end,
  check=function()
   return witch.y<=72 and witch.x>564,"at "..witch.x..","..witch.y
  end,
 },
 {
  name="cannot climb a ledge four tiles high",
  buttons={1,4},frames=240,
  setup=function() ledge(8) end,
  check=function()
   return witch.x<560,"at "..witch.x..","..witch.y
  end,
 },
 {
  name="jumps up through a branch three tiles up and stands on it",
  buttons={4},frames=50,
  setup=function()
   arena()
   for column=61,63 do mset(column,9,18) end
  end,
  check=function()
   return witch.y<=72,"feet at "..witch.y
  end,
 },
 {
  name="a full jump",
  buttons={4},frames=45,
  setup=arena,
  check=function()
   return highest<=70,"rose "..96-highest.." pixels"
  end,
 },
 {
  name="a tapped jump is a short hop",
  buttons={},frames=45,
  setup=function()
   arena()
   witch.vy,witch.air_frames=-jump_speed,coyote_frames
  end,
  check=function()
   return highest>85,"rose "..96-highest.." pixels"
  end,
 },
 {
  name="runs",
  buttons={1},frames=60,
  setup=arena,
  check=function()
   return witch.x-cauldron_x>58,"went "..witch.x-cauldron_x.." pixels in a second"
  end,
 },
 {
  name="what she says is written over her head",
  buttons={3},frames=5,every_frame=true,
  setup=arena,
  check=function()
   -- she cackles in pink, which nothing else near her is. she is in
   -- the middle of the screen, her feet at 96 and the view 8 lower.
   local written=0
   for x=30,98 do
    for y=74,88 do
     if pget(x,y)==14 then written+=1 end
    end
   end
   return written>20,written.." pink pixels over her head"
  end,
 },
 {
  name="comes to a dead stop after running left",
  buttons={},frames=120,
  setup=function()
   arena()
   witch.vx=-run_speed
  end,
  each=function()
   stopped_at=stopped_at or witch.vx==0 and witch.x
  end,
  check=function()
   local passed=stopped_at and witch.x==stopped_at
   stopped_at=nil
   return passed,"speed "..witch.vx.." at "..witch.x
  end,
 },
 {
  name="runs at half speed when poisoned",
  buttons={1},frames=60,
  setup=function()
   arena()
   witch.poison=poison_frames
  end,
  check=function()
   return witch.x-cauldron_x<45,"went "..witch.x-cauldron_x.." pixels in a second"
  end,
 },
 {
  name="the broom carries her a screen's width and sets her down",
  buttons={2},frames=70,
  setup=arena,
  check=function()
   local flown=witch.x-cauldron_x
   return flown>120 and flown<136 and witch.y==96 and highest>=80,
    "flew "..flown.." pixels, "..96-highest.." above the ground at most"
  end,
 },
 {
  name="the broom lifts her over a ledge four tiles high",
  buttons={2},frames=70,
  setup=function() ledge(8) end,
  check=function()
   return witch.x>600 and witch.y==64,"at "..witch.x..","..witch.y
  end,
 },
 {
  name="the broom has to rest, and will not fly her poisoned",
  buttons={2},frames=200,
  setup=function()
   arena()
   witch.poison=poison_frames
  end,
  check=function()
   -- poisoned for 180 frames, then one flight, which is still resting
   local flown=witch.x-cauldron_x
   return flown>0 and flown<136 and witch.broom_wait>0,
    "flew "..flown.." pixels in 200 frames, "..witch.broom_wait.." frames of rest to go"
  end,
 },
 {
  name="the world goes round: she runs left past its edge on solid ground",
  buttons={0},frames=200,every_frame=true,
  setup=function()
   arena()
   witch.x=60
  end,
  check=function()
   return witch.x<-150 and witch.y==96 and bare_frames==0,
    "at "..witch.x..","..witch.y..", "..bare_frames.." frames without ground drawn under her"
  end,
 },
 {
  name="a mushroom a lap away is the same mushroom",
  buttons={},frames=1,
  setup=function()
   arena()
   recipe={{kind=1,state=0}}
   add(mushrooms,{x=1000,y=96,kind=1})
   witch.x=-24
   pick_mushroom()
  end,
  check=function()
   return recipe[1].state==1 and #mushrooms==0,"slot state "..recipe[1].state
  end,
 },
 {
  name="the trip moves nothing: no pixel leaves its place, at one dose or at four",
  buttons={},frames=120,every_frame=true,
  setup=function()
   arena()
   -- with the bands of colour off, which would change the colour of
   -- her boots. standing, they are the only dark grey on the row above
   -- the ground, at 62 and 65; grey anywhere else near them is a boot
   -- that has been moved.
   trip_bands=-9
   witch.poison,witch.dose=poison_frames,4
   moved=0
  end,
  each=function()
   for x=54,73 do
    if x!=62 and x!=65 and pget(x,103)==5 then moved+=1 end
   end
  end,
  check=function()
   return moved==0,"her boots were seen out of place "..moved.." times in 120 frames"
  end,
 },
 {
  name="the trip turns the colours of the world in bands about her, and leaves the status bar alone",
  buttons={},frames=120,every_frame=true,
  setup=function()
   arena()
   witch.poison=poison_frames
   banded,bar_changed=0,0
  end,
  each=function()
   -- two places in the earth, 2 and 58 pixels from her and the same
   -- place in the earth's pattern, so the same colour until the trip
   -- puts them in different bands
   if pget(66,113)!=pget(122,113) then banded+=1 end
   -- and the black of the status bar, which nothing may recolour
   if pget(64,119)!=0 then bar_changed+=1 end
  end,
  check=function()
   dump_screen("trip_bands")
   return banded>60 and bar_changed==0,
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
  name="the deepest trip still holds 60 frames a second",
  buttons={},frames=90,every_frame=true,
  setup=function()
   arena()
   witch.dose,witch.poison,witch.poison_full=4,135,180
   busiest=0
  end,
  each=function()
   busiest=max(busiest,frame_cpu)
  end,
  check=function()
   return stat(7)==60,stat(7).." frames a second, cpu "..busiest.." at the most"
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
   -- and each dose lasts a second and a half longer than the one before
   return doses=="1231" and third_lasts==poison_frames+2*poison_more
    and witch.poison==poison_frames-1,
    "the doses went "..doses..", the third lasting "..third_lasts.." frames"
  end,
 },
 {
  name="the dose has no ceiling, but she is never slower than a fifth of her speed",
  buttons={1},frames=60,
  setup=function()
   arena()
   recipe={{kind=1,state=0}}
   for bite=1,7 do
    grow(6)
    pick_mushroom()
   end
  end,
  check=function()
   local went=witch.x-cauldron_x
   return witch.dose==7 and went>12 and went<17,
    "dose "..witch.dose..", went "..went.." pixels in a second"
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
    and recipe[3].state==1 and #mushrooms==0 and dance>2.9 and dance<3.1,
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
