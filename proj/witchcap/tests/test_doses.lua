-- test_doses.lua : what five doses and more do, one case at a time:
-- shape-shifting, eaten right mushrooms, slowing, sitting down and
-- getting up. (split from test_potion.lua when that cart neared 8192
-- tokens.)

cases={
 {
  name="at five doses the mushrooms are still themselves to look at",
  buttons={},frames=1,
  setup=function()
   arena()
   witch.poison,witch.dose=poison_frames,5
  end,
  check=function()
   -- draw_mushrooms shows a mushroom as another only when this is so
   return not (witch.trip>0 and witch.dose>5),"dose "..witch.dose
  end,
 },
 {
  name="at six doses a right mushroom picked is eaten and poisons her, and another mushroom turns into one",
  buttons={},frames=40,every_frame=true,
  setup=function()
   arena()
   recipe={{kind=2,state=0}}
   -- a row of redcaps to look at in the screenshot, which the recipe
   -- does not want, and the one it does at her feet
   for place=1,4 do
    add(mushrooms,{x=witch.x+20+place*10,y=96,kind=1})
   end
   grow(2)
   witch.poison,witch.dose=poison_frames,6
  end,
  check=function()
   dump_screen("shape_shift")
   pick_mushroom()
   local wanted_growing=0
   for mushroom in all(mushrooms) do
    if mushroom.kind==2 then wanted_growing+=1 end
   end
   return recipe[1].state==0 and witch.dose==7 and #mushrooms==4
    and wanted_growing==1,
    "slot "..recipe[1].state..", dose "..witch.dose..", "..#mushrooms
    .." of 5 still growing, "..wanted_growing.." of them the one wanted"
  end,
 },
 {
  name="at six doses the last mushroom growing, if it is wanted, is hers after all",
  buttons={},frames=2,
  setup=function()
   arena()
   recipe={{kind=2,state=0}}
   grow(2)
   witch.poison,witch.dose=poison_frames,6
  end,
  check=function()
   pick_mushroom()
   return recipe[1].state==1 and witch.dose==6,
    "slot "..recipe[1].state..", dose "..witch.dose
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
}
