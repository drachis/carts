-- test_recipe.lua : picking, the flight to the pot, brewing, unlocking,
-- the level picker and running out of time, one case at a time. the
-- cases and the arena are run by harness.lua. (split from
-- test_potion.lua when that cart passed 8192 tokens.)

cases={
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
  name="flying over the pot on the broom empties her basket into it",
  buttons={2},frames=40,
  setup=function()
   arena()
   recipe={{kind=1,state=1},{kind=5,state=1}}
   -- a little way short of the pot, facing it, high above the ground
   witch.x,witch.y=cauldron_x-40,60
   witch.grounded=false
  end,
  check=function()
   return witch.x>cauldron_x+12 and recipe[1].state>1 and recipe[2].state>1,
    "she is "..witch.x-cauldron_x.." past the pot, slots "
    ..recipe[1].state..recipe[2].state
  end,
 },
 {
  name="mushrooms delivered in the last second still brew when they land after the clock runs out",
  buttons={},frames=90,
  setup=function()
   arena()
   recipe={{kind=1,state=1},{kind=5,state=1},{kind=9,state=1},
    {kind=13,state=1},{kind=17,state=1}}
   frames_left=2
  end,
  check=function()
   return mode=="brewed","mode "..mode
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
