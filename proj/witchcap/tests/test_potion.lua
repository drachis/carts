-- test_potion.lua : poison and the trip, and the recipe's rules, one case
-- at a time on flat ground with only what the case needs. the cases and
-- the arena are run by harness.lua. (these were in test_witch.lua until
-- that cart, which is the whole game and its tests together, passed
-- pico-8's 8192 tokens and would not load.)

cases={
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
  name="a first mistake starts the ripples, and later ones deepen them and never start them again",
  buttons={},frames=360,
  setup=function()
   arena()
   recipe={{kind=1,state=0}}
   grow(6)
   pick_mushroom()
   weakest,bites,first_aura=99,1,0
  end,
  each=function()
   if bites==1 then first_aura=max(first_aura,aura) end
   -- two seconds after each, another
   if bites<3 and witch.poison<=poison_frames-120 then
    if bites==2 then after_second=aura end
    bites+=1
    grow(6)
    pick_mushroom()
   end
   if after_second then weakest=min(weakest,aura) end
  end,
  check=function()
   local second=after_second
   after_second=nil
   return first_aura>0.5 and second>0.7 and weakest>=second and aura>1.5,
    "ripples at "..first_aura.." after the first, "..second
    .." before the third, never under "..weakest.." after it, and "..aura
  end,
 },
 {
  name="when she has sat out nine doses she can tell the mushrooms apart again",
  buttons={},frames=2,
  setup=function()
   arena()
   witch.dose,witch.poison=9,poison_frames-sit_frames-1
  end,
  check=function()
   return witch.poison>0 and not witch.sat and not witch.confused,
    "sat "..tostr(witch.sat)..", confused "..tostr(witch.confused)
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
}
