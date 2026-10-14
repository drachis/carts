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
   -- she cackles in green, which nothing else near her is. she is in
   -- the middle of the screen, her feet at 96 and the view 8 lower.
   local written=0
   for x=30,98 do
    for y=74,88 do
     if pget(x,y)==11 then written+=1 end
    end
   end
   return written>20,written.." green pixels over her head"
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
  name="one dose of poison slows her by about a fifth",
  buttons={1},frames=60,
  setup=function()
   arena()
   witch.poison=poison_frames
  end,
  check=function()
   -- unpoisoned she goes 70 pixels in a second
   local went=witch.x-cauldron_x
   return went>50 and went<62,"went "..went.." pixels in a second"
  end,
 },
 {
  name="the broom carries her a screen's width and sets her down",
  buttons={2},frames=70,
  setup=arena,
  check=function()
   local flown=witch.x-cauldron_x
   -- from the ground it skims the ground, two pixels up
   return flown>120 and flown<136 and witch.y==96 and highest<95 and highest>=94,
    "flew "..flown.." pixels, "..96-highest.." above the ground at most"
  end,
 },
 {
  name="called in the air, the broom flies level at the height she was at",
  buttons={2},frames=30,
  setup=function()
   arena()
   -- as at the top of a jump
   witch.y,witch.vy,witch.grounded,witch.air_frames=70,0,false,coyote_frames
   lowest=0
  end,
  each=function()
   lowest=max(lowest,witch.y)
  end,
  check=function()
   return highest==70 and lowest==70 and witch.x-cauldron_x>80,
    "between "..96-lowest.." and "..96-highest.." pixels above the ground, "
    ..witch.x-cauldron_x.." pixels along"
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
  name="poisoned, the broom flies drunk: at a walk, wobbling higher, the way she faced, and sets her down",
  buttons={2},frames=90,
  setup=function()
   arena()
   witch.poison,witch.dose=poison_frames,4
  end,
  check=function()
   -- sober it flies 133 pixels, 14 above the ground. at a walk, 40
   -- frames of flight is 50 pixels, and a few more as she stops.
   local flown=witch.x-cauldron_x
   return flown>45 and flown<62 and 96-highest>=15 and witch.facing==1
    and witch.y==96 and witch.broom_wait>0,
    "flew "..flown.." pixels, "..96-highest.." above the ground at most, facing "
    ..witch.facing..", feet at "..witch.y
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
}
