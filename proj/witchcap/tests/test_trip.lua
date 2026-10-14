-- test_trip.lua : what the trip looks like and costs, one case at a
-- time: no pixel moved, the colours turned in rings about her and the
-- status bar left alone, nothing turned when she is well, and the cost
-- of the deepest trip in a real forest. (split from test_potion.lua when
-- that cart passed pico-8's 65535 characters of source.)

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
   for foot in all(hut.feet) do foot.x=clear_of_mushrooms(hut.x+foot.hip*4) end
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
}
